# Foundry Book — vendored offline copy

Full offline mirror of the official Foundry documentation content, so the authoritative
docs are available without network access.

- **Source repo:** https://github.com/foundry-rs/book.git
- **Rendered site:** https://getfoundry.sh (formerly https://book.getfoundry.sh)
- **LLM-full export:** https://www.getfoundry.sh/llms-full.txt
- **Pinned commit:** `8a3eab90e5f80aab7e0aa8e6dc7c62b950ad2ebc` (2026-06-29)
- **Reviewed:** 2026-07-18 — getting-started verified current vs getfoundry.sh; no drift. Companion Solidity reference bumped to 0.8.36.
- **License:** dual MIT / Apache-2.0 — see `LICENSE-MIT`, `LICENSE-APACHE` in this directory.

## Layout

- `pages/` — all documentation content (`.mdx`), mirroring the site URL structure. A page at
  `getfoundry.sh/forge/linting` is `pages/forge/linting.mdx`.
- `snippets/` — code examples and auto-generated CLI outputs that the pages pull in.

## Vocs include convention (important when reading pages)

The docs are built with Vocs. Code blocks are frequently **not inline** — they are pulled
from `snippets/` with an include directive, e.g.:

```
<<<@/snippets/projects/counter/test/Counter.t.sol
```

When a page shows such a line instead of a code block, open the referenced file under
`snippets/` to see the actual code. Auto-generated `--help` outputs live in
`snippets/output/`.

## What is NOT vendored

Vocs build machinery (`vocs.config.ts`, `sidebar/`, `package.json`, `bun.lock`, `public/`
images, React components) is intentionally omitted — only the doc content and its code
snippets are kept.

## Refreshing

```bash
git clone --depth 1 https://github.com/foundry-rs/book.git /tmp/foundry-book
DEST=references/foundry-book
rm -rf "$DEST/pages" "$DEST/snippets"
cp -R /tmp/foundry-book/src/pages   "$DEST/pages"
cp -R /tmp/foundry-book/src/snippets "$DEST/snippets"
cp /tmp/foundry-book/LICENSE-MIT /tmp/foundry-book/LICENSE-APACHE "$DEST/"
# then update the pinned commit + date above: git -C /tmp/foundry-book rev-parse HEAD
```

## High-value entry points

- `pages/forge/linting.mdx` + `pages/forge/linting/*.mdx` — the full `forge lint` rule catalogue
- `pages/reference/forge/` — every `forge` subcommand `--help` reference
- `pages/reference/cast/` — every `cast` subcommand reference
- `pages/guides/` — deploying, CREATE2, multi-chain, fork/invariant testing, stack-too-deep,
  gas optimization, docker, and the **Foundry v1.0 migration guide**
  (`pages/guides/migrations/foundry-v1.mdx`)
- `pages/config/` — full `foundry.toml` reference (profiles, compiler, testing, linter)
- `pages/introduction/prompting.mdx` — Foundry's own guidance for prompting AI assistants
- `pages/best-practices.mdx` — official best-practices guide
