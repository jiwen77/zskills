#!/usr/bin/env python3
"""Launch a command in a background Herdr tab and wake an agent on exit."""

from __future__ import annotations

import argparse
import datetime as dt
import json
import os
from pathlib import Path
import re
import shlex
import shutil
import signal
import subprocess
import sys
import tempfile
from typing import Any


NAME_RE = re.compile(r"[A-Za-z0-9_.-]{1,64}\Z")


class LaunchError(Exception):
    pass


def timestamp() -> str:
    return dt.datetime.now().astimezone().isoformat(timespec="seconds")


def has_control_characters(value: str) -> bool:
    return any(ord(char) < 32 or ord(char) == 127 for char in value)


def write_text(path: Path, value: str) -> None:
    path.write_text(value, encoding="utf-8")


def write_json(path: Path, value: dict[str, Any]) -> None:
    path.write_text(
        json.dumps(value, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )


def herdr_json(herdr: str, *arguments: str) -> dict[str, Any]:
    completed = subprocess.run(
        [herdr, *arguments],
        check=False,
        capture_output=True,
        text=True,
    )
    if completed.returncode != 0:
        detail = (completed.stderr or completed.stdout).strip()
        raise LaunchError(detail or f"herdr {' '.join(arguments)} failed")
    try:
        payload = json.loads(completed.stdout)
    except json.JSONDecodeError as error:
        raise LaunchError(f"herdr returned invalid JSON: {error}") from error
    if not isinstance(payload, dict) or not isinstance(payload.get("result"), dict):
        raise LaunchError("herdr returned an unexpected response")
    return payload


def herdr_run(herdr: str, *arguments: str) -> None:
    completed = subprocess.run(
        [herdr, *arguments],
        check=False,
        capture_output=True,
        text=True,
    )
    if completed.returncode != 0:
        detail = (completed.stderr or completed.stdout).strip()
        raise LaunchError(detail or f"herdr {' '.join(arguments)} failed")


def create_control_dir(requested: str | None, name: str) -> Path:
    if requested is None:
        path = Path(tempfile.mkdtemp(prefix=f"herdr-wake-{name}."))
    else:
        path = Path(requested).expanduser()
        if not path.is_absolute():
            path = Path.cwd() / path
        try:
            path.mkdir(mode=0o700, parents=True, exist_ok=False)
        except FileExistsError as error:
            raise LaunchError(f"control directory already exists: {path}") from error
    os.chmod(path, 0o700)
    return path.resolve()


def validate_target(herdr: str, target: str) -> None:
    try:
        herdr_json(herdr, "agent", "get", target)
        return
    except LaunchError:
        pass
    try:
        herdr_json(herdr, "pane", "get", target)
    except LaunchError as error:
        raise LaunchError(
            f"target is not a live Herdr agent or pane: {target}"
        ) from error


def parse_args(argv: list[str]) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Run a command in Herdr and wake an agent when it exits."
    )
    parser.add_argument("--name", required=True)
    parser.add_argument("--target-agent")
    parser.add_argument("--workspace")
    parser.add_argument("--cwd", default=os.getcwd())
    parser.add_argument("--control-dir")
    parser.add_argument("--artifact", action="append", default=[])
    parser.add_argument("--message")
    parser.add_argument("command", nargs=argparse.REMAINDER)
    args = parser.parse_args(argv)
    if args.command[:1] == ["--"]:
        args.command = args.command[1:]
    return args


def resolve_launch(args: argparse.Namespace) -> dict[str, Any]:
    if os.environ.get("HERDR_ENV") != "1":
        raise LaunchError("HERDR_ENV=1 is required; run this inside a Herdr pane")
    if not NAME_RE.fullmatch(args.name):
        raise LaunchError(
            "--name must use 1-64 letters, digits, dots, underscores, or hyphens"
        )
    if not args.command:
        raise LaunchError("COMMAND is required after --")
    if args.message is not None and has_control_characters(args.message):
        raise LaunchError("--message must not contain control characters")

    target_agent = args.target_agent or os.environ.get("HERDR_PANE_ID", "")
    workspace = args.workspace or os.environ.get("HERDR_WORKSPACE_ID", "")
    if not target_agent or has_control_characters(target_agent):
        raise LaunchError("--target-agent or HERDR_PANE_ID is required")
    if not workspace or has_control_characters(workspace):
        raise LaunchError("--workspace or HERDR_WORKSPACE_ID is required")

    herdr = shutil.which("herdr")
    if herdr is None:
        raise LaunchError("herdr is required")

    working_dir = Path(args.cwd).expanduser()
    try:
        working_dir = working_dir.resolve(strict=True)
    except FileNotFoundError as error:
        raise LaunchError(f"working directory is unavailable: {working_dir}") from error
    if not working_dir.is_dir():
        raise LaunchError(f"working directory is not a directory: {working_dir}")

    validate_target(herdr, target_agent)

    artifacts = []
    for artifact in args.artifact:
        artifact_path = Path(artifact).expanduser()
        if not artifact_path.is_absolute():
            artifact_path = working_dir / artifact_path
        artifacts.append(str(artifact_path.absolute()))

    return {
        "herdr": herdr,
        "name": args.name,
        "target_agent": target_agent,
        "workspace": workspace,
        "working_dir": str(working_dir),
        "artifacts": artifacts,
        "message": args.message,
        "command": args.command,
        "control_dir": args.control_dir,
    }


def launch(args: argparse.Namespace) -> int:
    config = resolve_launch(args)
    control_dir = create_control_dir(config.pop("control_dir"), config["name"])
    herdr = config["herdr"]

    try:
        created = herdr_json(
            herdr,
            "tab",
            "create",
            "--workspace",
            config["workspace"],
            "--cwd",
            config["working_dir"],
            "--label",
            config["name"],
            "--no-focus",
        )
        result = created["result"]
        job_tab = result["tab"]["tab_id"]
        job_pane = result["root_pane"]["pane_id"]
    except (KeyError, TypeError) as error:
        write_text(
            control_dir / "launch_failed",
            f"failed_at={timestamp()}\nreason=invalid tab response\n",
        )
        raise LaunchError("herdr tab create returned an unexpected response") from error
    except LaunchError as error:
        write_text(
            control_dir / "launch_failed", f"failed_at={timestamp()}\nreason={error}\n"
        )
        raise

    message = config["message"] or (
        f"[{config['name']} completed] Read {control_dir}/exit_status, "
        f"{control_dir}/runner.log, and {control_dir}/launch_info.json; "
        "verify artifacts and continue the current task."
    )
    manifest = {
        "version": 1,
        **config,
        "control_dir": str(control_dir),
        "job_tab": job_tab,
        "job_pane": job_pane,
        "message": message,
    }
    launch_info = {
        key: value
        for key, value in manifest.items()
        if key not in {"herdr", "message", "version"}
    }
    launch_info["launched_at"] = timestamp()
    write_json(control_dir / "manifest.json", manifest)
    write_json(control_dir / "launch_info.json", launch_info)
    write_text(control_dir / "notification_message", message + "\n")

    runner_command = shlex.join(
        [
            sys.executable,
            str(Path(__file__).resolve()),
            "--execute",
            str(control_dir / "manifest.json"),
        ]
    )
    try:
        herdr_run(herdr, "pane", "run", job_pane, runner_command)
    except LaunchError as error:
        write_text(
            control_dir / "launch_failed", f"failed_at={timestamp()}\nreason={error}\n"
        )
        try:
            herdr_run(herdr, "tab", "close", job_tab)
        except LaunchError:
            pass
        raise

    output = {
        "name": config["name"],
        "control_dir": str(control_dir),
        "target_agent": config["target_agent"],
        "job_tab": job_tab,
        "job_pane": job_pane,
    }
    print(json.dumps(output, ensure_ascii=False))
    return 0


def stream_command(manifest: dict[str, Any], log_path: Path) -> int:
    command = manifest["command"]
    with log_path.open("ab", buffering=0) as log:
        try:
            process = subprocess.Popen(
                command,
                cwd=manifest["working_dir"],
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
            )
        except OSError as error:
            line = f"run-and-notify: {error}\n".encode()
            log.write(line)
            sys.stdout.buffer.write(line)
            sys.stdout.buffer.flush()
            return 127

        assert process.stdout is not None
        try:
            while chunk := process.stdout.read(65536):
                log.write(chunk)
                sys.stdout.buffer.write(chunk)
                sys.stdout.buffer.flush()
            return process.wait()
        except KeyboardInterrupt:
            if process.poll() is None:
                process.send_signal(signal.SIGINT)
            return process.wait()


def append_notifier_log(
    control_dir: Path, heading: str, completed: subprocess.CompletedProcess[str]
) -> None:
    with (control_dir / "notifier.log").open("a", encoding="utf-8") as log:
        log.write(f"[{timestamp()}] {heading} exit={completed.returncode}\n")
        if completed.stdout:
            log.write(completed.stdout)
            if not completed.stdout.endswith("\n"):
                log.write("\n")
        if completed.stderr:
            log.write(completed.stderr)
            if not completed.stderr.endswith("\n"):
                log.write("\n")


def notify(manifest: dict[str, Any], status: int) -> None:
    control_dir = Path(manifest["control_dir"])
    herdr = manifest["herdr"]
    sound = "done" if status == 0 else "request"
    shown = subprocess.run(
        [
            herdr,
            "notification",
            "show",
            f"{manifest['name']} finished",
            "--body",
            f"exit={status}; evidence={control_dir}",
            "--sound",
            sound,
        ],
        check=False,
        capture_output=True,
        text=True,
    )
    append_notifier_log(control_dir, "notification show", shown)

    prompted = subprocess.run(
        [herdr, "agent", "prompt", manifest["target_agent"], manifest["message"]],
        check=False,
        capture_output=True,
        text=True,
    )
    append_notifier_log(control_dir, "agent prompt", prompted)
    if prompted.returncode == 0:
        write_text(
            control_dir / "notification_sent",
            f"sent_at={timestamp()}\ntarget_agent={manifest['target_agent']}\n",
        )
        (control_dir / "notification_failed").unlink(missing_ok=True)
    else:
        detail = (prompted.stderr or prompted.stdout).strip().replace("\n", " ")
        write_text(
            control_dir / "notification_failed",
            f"failed_at={timestamp()}\ntarget_agent={manifest['target_agent']}\nreason={detail}\n",
        )


def execute(manifest_path: Path) -> int:
    try:
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        print(f"run-and-notify: cannot read manifest: {error}", file=sys.stderr)
        return 2
    control_dir = Path(manifest["control_dir"])
    write_text(control_dir / "started_at", f"started_at={timestamp()}\n")
    status = stream_command(manifest, control_dir / "runner.log")
    write_text(control_dir / "exit_status", f"{status}\n")
    write_text(control_dir / "finished_at", f"finished_at={timestamp()}\n")
    notify(manifest, status)
    return status


def main(argv: list[str]) -> int:
    try:
        if argv[:1] == ["--execute"]:
            if len(argv) != 2:
                print(
                    "run-and-notify: --execute requires one manifest path",
                    file=sys.stderr,
                )
                return 2
            return execute(Path(argv[1]))
        return launch(parse_args(argv))
    except (LaunchError, OSError) as error:
        print(f"run-and-notify: {error}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
