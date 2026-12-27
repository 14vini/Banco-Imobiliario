# Architectural Decisions — BancoImo

> Lean decision log. Update only when a decision changes; never leave contradictory docs vs. code.

| Date | Decision | Rationale | Status |
|---|---|---|---|
| 2026-12-26 | Adopt the BaseSales-style orchestration workflow, adapted to this native iOS app | User approved applying the workflow; keep processes proportional to a solo SwiftUI project | Accepted |
| 2026-12-26 | Preserve the Dashboard refactor baseline (`primaryActionConsole`, `Tactile3DButton`) | User work in progress; no reverts or overwrites. Committed in `20b192f` | Accepted |
| 2026-12-26 | Keep money as `Decimal`, not integer cents | Whole codebase, `GameConfig` JSON, and `GameSyncPacket` use `Decimal`; conversion is a rewrite with no current benefit | Accepted |
| 2026-12-26 | Keep fixed board/rule enums; no white-label config layer | Offline board game with fixed Brazilian rules and no multi-tenant stores | Accepted |
| 2026-12-26 | Lean `docs/` + `BancoImoTests` XCTest target (14 tests) | Domain logic (rent, undo, persistence, history) had no automated coverage; `GameStorageServiceProtocol` already enables injection | Implemented (`1f523df`) |
| 2026-12-26 | Default to direct execution; independent `reviewer` sub-agent for non-trivial passes like design/UI | Avoid agent overhead on small changes while keeping independent verification for risky work | Accepted |
| 2026-12-26 | Unify 3D elevation in `AppTheme.Elevation` tokens; keep extruded edges, black outlines and quieter chrome | Cleaner, more elegant 3D aesthetic without rewriting the Dashboard refactor; reviewer fixes applied (Pause label, iPhone settings, dark mode, context menu, accessibility) | Implemented (`20b192f` + fixes) |
| 2026-12-27 | Apply Stitch playful 3D redesign and adaptive light/dark `Core/DesignSystem/` across all screens | Consistent playful aesthetic (`PlayfulPalette`, `Playful3DStyle`, `PlayfulComponents`, `PlayfulLobbyView`, `PlayfulMesaView`) with full dark-mode contrast and preserved iPad/iPhone parity | Implemented (`6c12ab1..d3eab40`) |
| 2026-12-27 | Make `AGENTS.md` the concise agent entry point and route detailed context by task | Avoid repeated full-document reads and generated-cache scans while retaining focused domain and decision references | Accepted |
| 2026-12-27 | Upgrade workflow with BaseSales orchestration strengths + `scripts/verify.sh`, keeping 4 lean `docs/` | Bring over complexity tiers, `coder`/`reviewer` contracts, blocking/suggestion triage, context invalidation, recorded pitfalls, and repeatable QA/visual checks without BaseSales's 9-file + per-feature `.md` overhead | Implemented |
| 2026-12-27 | Centralize Stitch keyframe animations in `Core/DesignSystem/PlayfulMotion.swift` | Reusable entrance/float/pop/tumble/delta animations with `@Environment(\.accessibilityReduceMotion)` support; avoids duplicating animation code per screen | Implemented |
