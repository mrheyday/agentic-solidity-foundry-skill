# Agent Skills Specification (bundled reference)

> **Source:** https://agentskills.io/specification · index: https://agentskills.io/llms.txt
> Bundled as an offline reference for authoring/validating skills. The cross-tool skill format
> adopted by Claude Code, OpenAI Codex, Cursor, and Gemini CLI.

## Directory structure

A skill is a directory containing, at minimum, a `SKILL.md`:

```
skill-name/
├── SKILL.md          # Required: metadata + instructions
├── scripts/          # Optional: executable code
├── references/       # Optional: documentation (this file lives here)
├── assets/           # Optional: templates, resources
└── ...
```

## `SKILL.md` frontmatter fields

| Field | Required | Constraints |
|-------|----------|-------------|
| `name` | Yes | 1–64 chars; lowercase `a-z0-9` + hyphens; no leading/trailing hyphen; no consecutive `--`; **must match the parent directory name**. |
| `description` | Yes | 1–1024 chars, non-empty. Describe **what** the skill does AND **when** to use it; include keywords agents can match. |
| `license` | No | License name or reference to a bundled license file. |
| `compatibility` | No | ≤500 chars. Environment requirements (intended product, system packages, network access). Most skills omit it. |
| `metadata` | No | Arbitrary string→string map for extra properties (e.g. `author`, `version`). Use unique-ish keys. |
| `allowed-tools` | No | Space-separated pre-approved tools, e.g. `Bash(git:*) Bash(jq:*) Read`. Experimental; support varies. |

Minimal example:
```markdown
---
name: skill-name
description: A description of what this skill does and when to use it.
---
```

## Progressive disclosure (loading model)

1. **Metadata** (~100 tokens): `name` + `description` loaded at startup for all skills.
2. **Instructions** (<5000 tokens recommended): the full `SKILL.md` body is loaded when the skill activates. Keep `SKILL.md` under ~500 lines; move detail to `references/`.
3. **Resources** (as needed): files in `scripts/`/`references/`/`assets/` load only when required — smaller, focused files mean less context burned.

## Conventions

- Reference other files with **relative paths from the skill root**, kept **one level deep** (avoid deep reference chains).
- Body content has no format restrictions; recommended sections: step-by-step instructions, input/output examples, common edge cases.

## Validation

Use the `skills-ref` reference library (https://github.com/agentskills/agentskills/tree/main/skills-ref):
```bash
skills-ref validate ./my-skill
```
Checks frontmatter validity and naming conventions.
