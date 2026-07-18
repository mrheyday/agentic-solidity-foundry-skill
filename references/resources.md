# Foundry & Solidity Resources

Authoritative resources for Foundry and Solidity development.

## Official Documentation

### Foundry
- **Foundry Book**: https://getfoundry.sh - Comprehensive guide (forge, anvil, cast, chisel). Formerly book.getfoundry.sh (redirects). LLM export: https://www.getfoundry.sh/llms-full.txt. Vendored offline copy: `references/foundry-book/`.
- **Foundry Book repo**: https://github.com/foundry-rs/book - Docs source (MDX). Vendored here at a pinned commit.
- **Foundry GitHub**: https://github.com/foundry-rs/foundry - Source code and issues
- **forge-std**: https://github.com/foundry-rs/forge-std - Standard library reference

### Solidity
- **Solidity Docs**: https://docs.soliditylang.org - Language reference
- **Solidity GitHub**: https://github.com/ethereum/solidity - Compiler source
- **Solidity Blog**: https://soliditylang.org/blog - Release notes and features

### Ethereum
- **Ethereum.org Developers**: https://ethereum.org/developers - Developer portal
- **EIPs**: https://eips.ethereum.org - Ethereum Improvement Proposals
- **Ethereum Stack Exchange**: https://ethereum.stackexchange.com - Q&A community

## Smart Contract Libraries

### Production-Ready
- **OpenZeppelin Contracts**: https://docs.openzeppelin.com/contracts - Audited implementations
  - ERC-20, ERC-721, ERC-1155 tokens
  - Access control, pausable, upgradeable
  - Security utilities

- **Solady**: https://github.com/Vectorized/solady - Gas-optimized utilities
  - Used by Coinbase, Optimism, Uniswap
  - Highly optimized ERC implementations

- **Solmate**: https://github.com/transmissions11/solmate - Minimalist implementations
  - Gas-efficient ERC tokens
  - Auth and utility contracts

## Security Resources

### Audit Firms
- **OpenZeppelin Security**: https://www.openzeppelin.com/security-audits
- **Trail of Bits**: https://blog.trailofbits.com
- **Consensys Diligence**: https://consensys.io/diligence

### Crowdsourced Audits
- **Code4rena**: https://code4rena.com - Competitive audits
- **Sherlock**: https://sherlock.xyz - Audit competitions
- **Immunefi**: https://immunefi.com - Bug bounties

### Vulnerability Resources
- **SWC Registry**: https://swcregistry.io - Smart Contract Weaknesses
- **Rekt News**: https://rekt.news - Exploit post-mortems
- **DeFiHackLabs**: https://github.com/SunWeb3Sec/DeFiHackLabs - Exploit reproductions
- **Snyk Vulnerability DB**: https://security.snyk.io - Disclosed advisories per package/version (scan deps like `@openzeppelin/contracts` before pinning/bumping)
- **Weird ERC-20 list**: https://github.com/d-xo/weird-erc20 - Non-standard token behaviours to defend against (see `security.md`)

### Security Tools
- **Slither**: https://github.com/crytic/slither - Static analysis
- **Aderyn**: https://github.com/Cyfrin/aderyn - Rust static analyzer
- **Mythril**: https://mythril.ai - Symbolic execution
- **Echidna**: https://github.com/crytic/echidna - Fuzzing
- **Halmos**: https://github.com/a16z/halmos - Symbolic testing (Foundry-style)
- **Certora**: https://www.certora.com - Formal verification

### Claude Skills for Smart-Contract Security
The blockchain skill ecosystem is still sparse, but these are worth knowing (vet `SKILL.md` + scripts before installing). **Bundled offline copies/digests live in `external/` — see `external/INDEX.md`:**
- **Trail of Bits — Building Secure Contracts**: https://github.com/trailofbits/skills - Platform-specific scanners + a `/secure-workflow-guide` (the 5-step review) and `/audit-prep-assistant`. Local: `external/trailofbits-skills.md`.
- **SecSkills — Web3 Pentesting**: https://github.com/trilwu/secskills - Attack vectors, DeFi exploits, weird-token analysis, Hardhat/Foundry examples. Local: `external/secskills.md`.
- **Agent Skills specification**: https://agentskills.io/specification - The cross-tool skill format (Claude Code, Codex, Cursor, Gemini CLI) for authoring your own. Local: `external/agent-skills-spec.md`.
- **Weird ERC-20**: https://github.com/d-xo/weird-erc20 - Non-standard token behaviours. Local: `external/weird-erc20.md`.
- **Snyk survey (digest)**: smart-contract Claude skills + audit workflow. Local: `external/snyk-claude-skills-blockchain-digest.md`.

## Learning Resources

### Interactive
- **Solidity by Example**: https://solidity-by-example.org - Runnable code examples
- **CryptoZombies**: https://cryptozombies.io - Gamified learning
- **SpeedRun Ethereum**: https://speedrunethereum.com - Hands-on challenges

### Courses
- **Cyfrin Updraft**: https://updraft.cyfrin.io - Patrick Collins courses
- **Alchemy University**: https://university.alchemy.com - Web3 development

### Patterns & Best Practices
- **Solidity Patterns**: https://docs.soliditylang.org/en/latest/common-patterns.html
- **OpenZeppelin Docs**: https://docs.openzeppelin.com/contracts - Implementation guides

## Development Tools

### IDEs & Editors
- **VS Code + Solidity Extension**: https://marketplace.visualstudio.com/items?itemName=JuanBlanco.solidity
- **Remix IDE**: https://remix.ethereum.org - Browser-based

### Testing & Debugging
- **Tenderly**: https://tenderly.co - Transaction debugging
- **Phalcon**: https://explorer.phalcon.xyz - Transaction analysis

### Infrastructure
- **Alchemy**: https://www.alchemy.com - RPC provider
- **Infura**: https://www.infura.io - RPC provider
- **QuickNode**: https://www.quicknode.com - RPC provider

## Community

### Discussion
- **Foundry Telegram**: https://t.me/foundry_rs
- **Ethereum R&D Discord**: https://discord.gg/ethereum-r-d
- **OpenZeppelin Forum**: https://forum.openzeppelin.com

### Research
- **Paradigm Research**: https://www.paradigm.xyz/writing
- **a]16z Crypto Research**: https://a16zcrypto.com/research

## Quick Reference

### Getting Started Path
1. **Solidity by Example** - Learn syntax
2. **Foundry Book** - Learn tooling
3. **OpenZeppelin Docs** - Learn patterns
4. **Code4rena Reports** - Learn security

### Testing Best Practices
1. **forge-std** - Test utilities
2. **Foundry Book Testing** - Fuzz and invariant testing
3. **DeFiHackLabs** - Real exploit patterns

### Security Path
1. **OpenZeppelin Audit Readiness** - Preparation
2. **Trail of Bits Blog** - Deep dives
3. **Code4rena** - Real audit reports

## More Useful Links

### EVM & opcodes
- **evm.codes**: https://www.evm.codes — interactive opcode reference + playground (gas, stack effects).
- **EVM Codes precompiles**: https://www.evm.codes/precompiled
- **ethervm.io**: https://www.ethervm.io — opcode reference + online decompiler.
- **EVM deep dive (noxx)**: https://noxx.substack.com — EVM internals series.

### Standards & normative specs
- **EIPs / ERCs**: https://eips.ethereum.org — canonical registry (browse `/EIPS/eip-N`).
- **Ethereum dev docs**: https://ethereum.org/developers/docs
- **Execution specs**: https://github.com/ethereum/execution-specs — the reference EVM spec.
- **Uniswap v4 / Permit2 docs**: https://docs.uniswap.org

### Gas-optimized libraries
- **Solady**: https://github.com/Vectorized/solady — highly gas-optimized (assembly) library (the one this skill's libs lean on).
- **Solmate**: https://github.com/transmissions11/solmate — minimalist building blocks.
- **PRBMath**: https://github.com/PaulRBerg/prb-math — fixed-point math.
- **forge-std**: https://github.com/foundry-rs/forge-std — test/script standard library.
- **Permit2**: https://github.com/Uniswap/permit2 — signature-based token approvals.

### Security tooling (static / dynamic / symbolic)
- **Slither**: https://github.com/crytic/slither — static analyzer.
- **Aderyn**: https://github.com/Cyfrin/aderyn — Rust static analyzer.
- **4naly3er**: https://github.com/Picodes/4naly3er — automated findings report.
- **Echidna**: https://github.com/crytic/echidna — property fuzzer.
- **Medusa**: https://github.com/crytic/medusa — parallel fuzzer.
- **Halmos**: https://github.com/a16z/halmos — symbolic/bounded model checker (pairs with `forge`).
- **Building Secure Contracts (Trail of Bits)**: https://github.com/crytic/building-secure-contracts — the canonical secure-dev guide.

### Audit findings & exploit databases
- **Solodit**: https://solodit.xyz — aggregated audit findings across firms/contests.
- **DeFiHackLabs**: https://github.com/SunWeb3Sec/DeFiHackLabs — reproducible exploit PoCs in Foundry.
- **SWC Registry**: https://swcregistry.io — smart-contract weakness classification.

### Signature / selector / calldata databases
- **Openchain signatures**: https://openchain.xyz/signatures — 4byte selector & event-topic DB.
- **4byte directory**: https://www.4byte.directory
- **abi.ninja**: https://abi.ninja — interact with any verified contract.
- **Ethereum Signature DB (samczsun)**: https://sig.eth.samczsun.com

### Practice / CTF
- **Ethernaut**: https://ethernaut.openzeppelin.com — wargame.
- **Damn Vulnerable DeFi**: https://www.damnvulnerabledefi.xyz — Foundry challenges.
- **Secureum**: https://github.com/x676f64/secureum-mind_map — security curriculum + RACE quizzes.

### Explorers & infra
- **Etherscan**: https://etherscan.io — explorer + verified source + read/write.
- **Blockscout**: https://www.blockscout.com — open-source explorer.
- **Chainlist**: https://chainlist.org — chain IDs + public RPC endpoints (for `--rpc-url`/`foundry.toml`).

### Blogs & newsletters
**Language & tooling**
- **Solidity blog**: https://soliditylang.org/blog — compiler releases, language design notes (authoritative for version changes).
- **Foundry changelog**: https://github.com/foundry-rs/foundry/releases
- **RareSkills**: https://www.rareskills.io/blog — Solidity, gas, assembly, ZK deep dives.
- **pcaversaccio**: https://pcaversaccio.com/blog — low-level Solidity/EVM, security.

**Security research**
- **samczsun**: https://samczsun.com — canonical exploit post-mortems & research.
- **Trail of Bits**: https://blog.trailofbits.com — tooling + audit deep dives.
- **OpenZeppelin blog**: https://blog.openzeppelin.com
- **Dedaub**: https://dedaub.com/blog — static analysis & incident analysis.
- **Zellic**: https://www.zellic.io/blog · **Sigma Prime**: https://blog.sigmaprime.io · **0xMacro**: https://0xmacro.com/blog
- **Consensys Diligence**: https://consensys.io/diligence/blog

**EVM / MEV / research**
- **Vitalik Buterin**: https://vitalik.eth.limo — protocol/EVM essays.
- **Flashbots writings**: https://writings.flashbots.net — MEV research.
- **Paradigm**: https://www.paradigm.xyz/writing · **a16z crypto**: https://a16zcrypto.com/research
- **noxx (EVM deep dives)**: https://noxx.substack.com

**Newsletters**
- **Week in Ethereum News**: https://weekinethereumnews.com
- **Ethereum Foundation blog**: https://blog.ethereum.org — protocol/fork announcements.

## Version Context

Current versions:
- **Foundry**: latest (1.7.x line; `foundryup` to update)
- **Solidity**: 0.8.36 (EVM target Osaka/Fusaka by default)
- **OpenZeppelin Contracts**: v5.x
- **forge-std**: v1.9.x
