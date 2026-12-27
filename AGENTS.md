# BancoImo Agent Guide

## Fast orientation

1. Check `git status --short` before editing; preserve unrelated user work.
2. Read this file and load only the docs relevant to the task:

| Need | Read |
| --- | --- |
| App structure, module paths, build/test/QA scripts | `docs/ARCHITECTURE.md` |
| Rules, money, persistence, P2P, or view-model behavior | `docs/DOMAIN.md` |
| Trade-offs, prior constraints, or architectural history | `docs/DECISIONS.md` |
| Task sizing, contracts, agent roles, pitfalls, handoff | `docs/WORKFLOW.md` |

Do not scan `.build/`, `.build_derived/`, `scratch/`, or `scratch_module_cache/`. They are generated caches, not source context.

## Project invariants

- Native SwiftUI app; no external packages or backend.
- The host owns all mutable game state (`GameViewModel`); connected clients send `PlayerNetworkAction` intents only.
- Keep money as `Decimal`; format it through `CurrencyFormatter` / `asCurrency`.
- Preserve `GameStorageServiceProtocol` injection for unit testability.
- Portuguese (Brazil) is the language for user-visible UI strings and code/domain comments.
- Preserve adaptive light/dark contrast (`PlayfulPalette`): `PlayfulPalette.ink` flips light in dark mode, so always use `PlayfulPalette.inkDeep` on fixed bright/gold/yellow surfaces. Keep iPhone (`PlayfulMesaView`) and iPad (`GameDashboardView`) feature parity, and consult `screens/` for Stitch visual references.
- Every `.swift` file in `BancoImo/` and `BancoImoTests/` must keep its Xcode header (`//  FileName.swift` + `Created by`), and every SwiftUI `View` must include `#Preview`.

## Efficient delivery loop

- **Localized change:** inspect the named code path, implement directly, and validate. No contract or subagents.
- **Intermediate or risky change:** state a short inline contract (`objective`, `scope`, `invariants`, `acceptance`) before editing, implement with one owner, and validate behavior.
- **Complex or cross-cutting change:** split parallel `coder` tasks **only** on disjoint file scopes (never two writers on the same file), consolidate, and run an independent read-only `reviewer` check (`blocking` vs `suggestion` triage).

Investigate unanswered questions only; rely on `docs/` for already-validated facts, and update the single canonical doc in the same commit whenever code invalidates it. Cap focused retries at 2 attempts before escalating with command output.

## Validation

| Change | Minimum evidence |
| --- | --- |
| Docs/process only | `./scripts/verify.sh hygiene` (or `git diff --check` + link review) |
| SwiftUI presentation / theme | `./scripts/verify.sh quick` + `./scripts/verify.sh visual` (light & dark) for visual passes |
| Models, rules, persistence, or networking | `./scripts/verify.sh all` (hygiene + build + XCTest) |

See `docs/ARCHITECTURE.md` for underlying `xcodebuild` commands. Never claim a build, test, or screenshot check passed without its actual output.

## Handoff

Report the outcome, files changed, validation actually run, and any remaining risk.
