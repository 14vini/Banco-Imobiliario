# Lean Execution Workflow — BancoImo

`AGENTS.md` is the automatic entry point for every session. This document defines the project's orchestration, review, context-freshness, and quality guardrails—combining BaseSales's structured multi-agent rigor with a lean footprint suited to a native iOS app (no per-feature `.md` sprawl).

## 1. Load only relevant context

Start with `git status --short`, `AGENTS.md`, and `docs/ARCHITECTURE.md`. Load additional files only on demand:

| Task involves | Canonical source |
| --- | --- |
| Game rules, balances, persistence, transactions, P2P intents | `docs/DOMAIN.md` |
| A trade-off, prior constraint, or changed architecture | `docs/DECISIONS.md` |
| Visual reference for Stitch UI screens | `screens/` HTML mockups |
| One named component or feature | That code path and its tests in `BancoImoTests/` |

### Context freshness & invalidation

- `docs/ARCHITECTURE.md` and `docs/DOMAIN.md` record their source paths and `Validated: YYYY-MM-DD` date.
- Do not rediscover facts that are already validated unless the code in question is changing or contradicts the doc.
- **Invalidation rule:** whenever a change alters module layout, design tokens, game rules, persistence, P2P packets, or build commands, update the single canonical doc in the **same commit**. Never duplicate facts across files or scatter planning docs inside `BancoImo/`.

## 2. Complexity tiers & orchestration

| Complexity | Examples | Process |
| --- | --- | --- |
| **Localized** | Copy tweak, single-view bugfix, focused test | Direct execution, no contract, no subagents |
| **Intermediate** | Multi-file feature polish, single-screen UI pass, new rule + tests | Short contract, single owner, full build/test check |
| **Complex / Cross-cutting** | Multi-screen theme overhaul, architecture/model/P2P refactor | Short contract + parallel `coder` tasks on **disjoint scopes** + consolidation + independent read-only `reviewer` |

Parallelize **only** when tasks are independent, file scopes are mutually exclusive, and coordination overhead is justified. Never assign two writers to the same file.

## 3. Short task contract & agent roles

Use this contract for Intermediate and Complex tasks:

```text
objective:  measurable outcome
scope:      exclusive files allowed to change
invariants: behavior/tokens that must not break
acceptance: exact build, test, or simulator checks
```

### Lean agent registry (on demand only)

| Role | Access | Rules | Required report |
| --- | --- | --- | --- |
| `coder` | Read/write inside contracted `scope` | Never edit outside `scope`; no unapproved dependencies; preserve unrelated dirty files | `status \| summary \| files_changed \| validation_run \| discoveries_or_risks` |
| `reviewer` | Read-only + read-only validation commands | Never edits files; does not trust executor self-reports; cites `file:line` or command output | Same, plus issues classified as **blocking** vs **suggestion** |

Vague reports ("done") without concrete validation output are not accepted.

## 4. Validation & retry policy

Use [`scripts/verify.sh`](../scripts/verify.sh) (or the underlying `xcodebuild` commands in `docs/ARCHITECTURE.md`):

| Change type | Required check |
| --- | --- |
| Docs / workflow / scripts | `./scripts/verify.sh hygiene` |
| SwiftUI views / DesignSystem / Dark mode | `./scripts/verify.sh quick` + `./scripts/verify.sh visual` when visual contrast/layout changed |
| Core models, `GameViewModel`, persistence, P2P | `./scripts/verify.sh all` |

**Retry cap:** on failure, diagnose the smallest failing layer, preserve useful findings, and retry only that layer. After **2 unsuccessful focused retries**, stop and report the blocker with the exact command output.

## 5. Recorded pitfalls (guardrails)

1. **Dark-mode token inversion:** `PlayfulPalette.ink` becomes `#F5F7FC` in dark mode. Always use `PlayfulPalette.inkDeep` on fixed bright/gold/yellow badges, chips, and buttons, and pair `List` modals over `PlayfulStage` gradients with `.scrollContentBackground(.hidden)`.
2. **Build ≠ visual pass:** `xcodebuild` cannot catch contrast regressions, clipped labels, or light-mode bevel ghosting. Use `./scripts/verify.sh visual` for UI changes.
3. **Header & preview hygiene:** all `.swift` files keep the standard Xcode header (`//  FileName.swift` + `Created by`) and SwiftUI `View`s keep `#Preview`, enforced by `./scripts/verify.sh hygiene`.
4. **Test isolation:** inject a fake `GameStorageServiceProtocol` in `GameViewModelTests` instead of touching shared `UserDefaults`.
5. **Working-tree discipline:** check `git status --short` before staging; never commit generated caches (`.build*`, `scratch*`) or unrelated files.
6. **3D rotation bug on iOS 27.2 simulator:** `rotation3DEffect(perspective:)` on a medallion with `.playful3DSurface` (offset extrusion + shadow) inflates the view into a giant diagonal artifact. Use `PlayfulFloat3DModifier` (2D offset + subtle scale/rotation) instead, and verify visually after any animation change.

## 6. Documentation ownership

| What changed | Update |
| --- | --- |
| Structure, source locations, DesignSystem paths, toolchain, QA scripts | `docs/ARCHITECTURE.md` |
| Rules, model semantics, persistence, P2P intents | `docs/DOMAIN.md` |
| Durable trade-off or project constraint | `docs/DECISIONS.md` |
| Delivery process, orchestration, or recorded pitfalls | `docs/WORKFLOW.md` or `AGENTS.md` |

## 7. Handoff standard

Every handoff states: **outcome**, **files changed**, **validation actually run**, and **remaining risks**. Code edited without verification is not finished.
