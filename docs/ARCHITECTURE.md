# Architecture — BancoImo

> Validated: 2026-12-26 · Source of truth: `BancoImo.xcodeproj`, `BancoImo/**` · Confidence: high

## Stack

- **Native iOS app** (SwiftUI, Swift 5.0 language mode, iOS 26.4 deployment target, Xcode 27.2 / Swift 6.4.2).
- **No external packages**, no backend, no accounts/auth, no CI configuration.
- **Local P2P**: Apple `MultipeerConnectivity` (`_bancoimo-p2p._tcp`), QR pairing, full-state snapshot broadcast.
- **Persistence**: JSON encoded `GameConfig` in `UserDefaults` behind `GameStorageServiceProtocol`.
- **UI**: Neo-brutalist / playful theme centralized in `Core/Utilities/AppTheme.swift`; reusable tactile controls in `Core/Components/`.

## Module organization

```
BancoImo/
  App/            BancoImoApp, ContentView (root routing + scenePhase lifecycle)
  Core/
    Models/       Player, Property, Transaction, PlayerColor, BalanceHistoryPoint, GameConfig, NetworkPackets
    Services/     GameStorageService, MultipeerGameService
    Utilities/    AppTheme, CurrencyFormatter, HapticManager, SoundManager
    ViewModels/   GameViewModel (@Observable, @MainActor, single authoritative host state)
    Components/   Tactile3DButton
  Features/
    Splash/ Setup/ Dashboard/ DiceRoller/ Properties/ Transactions/ Multiplayer/
BancoImoTests/    XCTest unit tests for domain logic
docs/             Architecture, decisions, domain, workflow (outside source)
```

## Runtime topology

| Device | Role | Responsibilities |
|---|---|---|
| iPad / standalone | `.host` (`Mesa Central`) | Owns `GameViewModel`, executes all financial/property mutations, persists to `UserDefaults`, broadcasts `GameSyncPacket` |
| iPhone | `.client` (`Carteira Pessoal`) | Claims a player, renders `latestGamePacket`, sends `PlayerNetworkAction` intents to host; never mutates authoritative state |

Rules derived from the code:
- All mutations execute on the host; clients send intents only.
- Every state mutation triggers `saveToUserDefaults()` → `broadcastCurrentState()`.
- `GameViewModel` is the single source of truth on the host; `MultipeerGameService.shared` is the shared P2P singleton.

## Conventions

- Money is `Decimal` (`Player.balance`, `Transaction.amount`, property prices/rents); displayed via `CurrencyFormatter`/`asCurrency`. **Do not convert to integer cents** — would require a migration across models, persistence, and packets.
- Board data (`Property.defaultProperties()`, 28 properties) and `TransactionType` / `PropertyGroupType` / `PlayerColor` enums are fixed game rules, not white-label configuration.
- User-facing strings and docs/comments are in Portuguese (Brazilian Banco Imobiliário).
- Keep `GameStorageServiceProtocol` injected so view-model logic is unit-testable with a fake.

## Validation

```sh
xcodebuild -project BancoImo.xcodeproj -scheme BancoImo \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath .build_derived build

xcodebuild -project BancoImo.xcodeproj -scheme BancoImo \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -derivedDataPath .build_derived test
```

Use a concrete installed simulator for `test`; check `xcrun simctl list devices available` if the name differs. `.build_derived` contains stale paths from a previous location (`/Users/kaua/Desktop/BancoImo`); harmless warnings, can be cleaned if needed.
