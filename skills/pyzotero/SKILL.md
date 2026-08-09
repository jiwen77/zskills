---
name: pyzotero
description: Provide a Zotero-first source-acquisition layer for academic papers. Use when the user gives a paper title, DOI, arXiv ID, or Zotero item key; asks to find or search for a paper; or when paper-skim, paper-summary, paper-tutor, or another paper skill needs to resolve a paper from an identifier. Probe local Zotero even when the user does not mention it. If the service is available, search the local library and reusable full text first; if it is unavailable, misses, or lacks sufficient material, continue immediately to the original paper page and web sources. Skip this skill when the user already supplied readable full text and needs no library context. Acquire sources only; do not replace the task-specific paper skill.
---

# Zotero First

Use local Zotero as an optional first source layer. Reuse a good match when available and fall back immediately when it is not, without blocking the paper task.

## Default route

1. Decide whether source acquisition is needed. If the user already supplied a readable PDF or full text, use it directly.
2. Probe Zotero without blocking:
   - Prefer a callable Zotero MCP search tool in the current session.
   - Otherwise, when a Zotero plugin or helper is installed, load its Zotero skill and use its `status` or `probe` route before searching.
   - Resolve the active plugin location dynamically; never hardcode a versioned cache path.
3. If the service is missing, stopped, unavailable through tools, or fails its probe, continue immediately to the original paper page or web search. An implicit preflight must not ask the user to start, restart, or configure Zotero.
4. Search in this order:
   - Exact Zotero item key, DOI, or arXiv ID.
   - Full title.
   - Normalized title, disambiguated with first author and year.
5. On a match, read metadata and the abstract first. Read indexed full text or attachments only when the task needs the paper body, and read notes or annotations only when the user's reading history matters.
6. Hand sufficient local material to the active paper skill. If the library record is incomplete, retain the match metadata and fill the gap from a primary source.

## Coordination with paper skills

- `paper-skim`: Supply the title, abstract, full text, or attachment; leave the triage decision to `paper-skim`.
- `paper-summary`: Supply library material; leave the structured summary to `paper-summary`.
- `paper-tutor`: Prefer a source that supports paragraph-by-paragraph reading; leave the teaching loop to `paper-tutor`.
- `paper-remark` and `literature-note`: Supply sources and existing library content without taking over their output formats.

## Reporting

- For an implicit hit, say briefly that the paper was found in local Zotero and include the item key only when useful. Do not dump the library record.
- For an explicit Zotero request, return the title, authors, year, item key, and availability of abstract, full text, notes, or annotations.
- Distinguish paper text, Zotero metadata, user notes or annotations, and your own inference.

## Constraints

- Keep implicit Zotero-first access read-only. Never import records, modify items, restart Zotero, or change preferences automatically.
- Do not choose arbitrarily among fuzzy matches; resolve ambiguity with DOI, arXiv ID, authors, and year.
- A Zotero match does not guarantee complete full text. Never present metadata or an abstract as a full-paper reading.
