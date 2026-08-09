---
name: paper-skim
description: Quickly skim one academic paper and decide whether it deserves deeper reading. Use when the user provides a title, DOI, arXiv ID, URL, PDF, screenshot, or text and asks to skim, triage, assess relevance, or decide whether the paper is worth reading. Explicit paper-triage requests take precedence over generic summary skills. Return a short, evidence-grounded response in chat only; do not create or modify Markdown, HTML, Zotero, Obsidian, or other note files.
---

# Paper Skim

Use the least reading needed to decide whether the paper deserves a deeper investment. Do not turn the skim into a full-paper summary.

## Workflow

1. Establish the paper and the available evidence. If the user has not provided readable full text, apply the non-blocking Zotero-first route from `pyzotero`; use a sufficient local match, otherwise continue to the original paper page. State when the assessment relies mainly on the abstract.
2. Inspect the title, abstract, introduction, section headings, figures and captions, tables, and conclusion. Consult related work or references only when needed to judge novelty or relevance.
3. Extract the research problem, central claim, method outline, key evidence, main assumptions, and obvious limitations.
4. Judge relevance against the user's research goal. If the goal is unknown, assess the paper on its own merits without pausing to ask.
5. Give one clear reading decision and the next useful action.

## Reading decision

Choose exactly one primary decision:

- **Worth a deep read**: The problem is highly relevant and the method or evidence deserves close inspection.
- **Read after background work**: The paper matters, but missing prerequisites would block useful reading.
- **Reference only**: Part of the paper is useful, but line-by-line reading is not worth the time.
- **Skip**: Relevance, novelty, or evidential strength is too limited.

Assign high, medium, or low confidence and justify it in one sentence.

## Chat response

Keep the default response to roughly one screen and use this order:

1. **Decision**: Primary decision, confidence, and one-sentence rationale.
2. **One-line positioning**: The problem the paper addresses.
3. **Central claim**: What the authors claim to advance.
4. **Method and evidence**: How it works and what supports the claim.
5. **Main risk**: The assumption, comparison, or evidence gap most worth questioning.
6. **Relevance**: What the user can reuse, cite only, or ignore.
7. **If continuing**: The sections to read first or the background to learn.

Use the user's language unless they ask otherwise.

## Constraints

- Separate author claims, direct paper evidence, and your own inference.
- Do not treat strong abstract wording as proof.
- Do not invent unavailable experimental numbers, equations, or section content.
- Do not expand into paragraph-by-paragraph translation, full derivations, or large tables unless they directly affect the decision.
- Answer only in chat; never save, synchronize, or generate note files automatically.
