# External References (bundled, offline)

Self-contained local copies / digests of external resources, so the skill doesn't depend on live
URLs. Each file carries its source URL and license. **Vet `SKILL.md` + scripts before installing any
third-party skill named here.**

| File | What it is | Source | License |
|------|-----------|--------|---------|
| `agent-skills-spec.md` | The Agent Skills format spec (frontmatter fields, layout, progressive disclosure, validation) — for authoring/validating skills. | agentskills.io/specification | Docs (attributed) |
| `weird-erc20.md` | Catalogue of non-standard ERC-20 behaviours + Foundry mock-testing guidance. | github.com/d-xo/weird-erc20 | Summary (attributed) |
| `snyk-claude-skills-blockchain-digest.md` | Digest of Snyk's survey of smart-contract Claude skills + audit workflow / vuln classes / dependency-scanning guidance. | snyk.io article | Digest (article © Snyk) |
| `trailofbits-skills.md` | Trail of Bits' security skills marketplace README (scanners, `/secure-workflow-guide`, `/audit-prep-assistant`). | github.com/trailofbits/skills | CC-BY-SA 4.0 |
| `secskills.md` | SecSkills web3/security skills + subagents README. | github.com/trilwu/secskills | MIT |

Related local material: the audit workflow, weird-token defences, and dependency-scanning notes are
also woven into `../security.md`; the link list lives in `../resources.md`; the official Solidity
0.8.34 language docs are bundled under `../solidity-0.8.34-language/`.
