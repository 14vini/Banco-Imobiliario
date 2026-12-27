# Architectural Decisions — BancoImo

> Lean decision log. Update only when a decision changes; never leave contradictory docs vs. code.

| Date | Decision | Rationale | Status |
|---|---|---|---|
| 2026-12-26 | Adopt the BaseSales-style orchestration workflow, adapted to this native iOS app | User approved applying the workflow; keep processes proportional to a solo SwiftUI project | Accepted |
| 2026-12-26 | Preserve the 4 uncommitted Dashboard refactor files as-is | User work in progress (`primaryActionConsole`, `Tactile3DButton`); no reverts or overwrites | Active |
| 2026-12-26 | Keep money as `Decimal`, not integer cents | Whole codebase, `GameConfig` JSON, and `GameSyncPacket` use `Decimal`; conversion is a rewrite with no current benefit | Accepted |
| 2026-12-26 | Keep fixed board/rule enums; no white-label config layer | Offline board game with fixed Brazilian rules and no multi-tenant stores | Accepted |
| 2026-12-26 | Add lean `docs/` + `BancoImoTests` XCTest target | Domain logic (rent, undo, persistence, history) has no automated coverage; `GameStorageServiceProtocol` already enables injection | Implementing |
| 2026-12-26 | Default to direct execution; independent `reviewer` sub-agent for non-trivial passes like design/UI | Avoid agent overhead on small changes while keeping independent verification for risky work | Accepted |
| 2026-12-26 | Unify 3D elevation in `AppTheme.Elevation` tokens; keep extruded edges, black outlines and quieter chrome | Cleaner, more elegant 3D aesthetic without rewriting the WIP Dashboard refactor or changing behavior | Accepted |
