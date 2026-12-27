# Architecture — BancoImo

> Validated: 2026-12-27 · Source of truth: `BancoImo.xcodeproj`, `BancoImo/**`, `screens/**`, `scripts/**` · Confidence: high

## Stack

- **Native iOS app** (SwiftUI, Swift 5.0 language mode, iOS 26.4 deployment target, Xcode `PBXFileSystemSynchronizedRootGroup` folder sync).
- **No external packages**, no backend, no accounts/auth, no CI configuration.
- **Local P2P**: Apple `MultipeerConnectivity` (`_bancoimo-p2p._tcp`), QR pairing, full-state snapshot broadcast.
- **Persistence**: JSON-encoded `GameConfig` in `UserDefaults` behind `GameStorageServiceProtocol`.
- **UI & Design System**: Adaptive light/dark playful 3D Stitch design system centralized in `Core/DesignSystem/` (`PlayfulPalette`, `Playful3DStyle`, `PlayfulComponents`), alongside `Core/Utilities/AppTheme.swift` and `Core/Components/Tactile3DButton.swift`. Visual HTML mockups live in `screens/`.

## Module organization

```text
BancoImo/
  App/            BancoImoApp, ContentView (root splash + role/size-class routing + scenePhase)
  Core/
    DesignSystem/ PlayfulPalette (adaptive light/dark & PlayfulStage), Playful3DStyle, PlayfulComponents
    Models/       Player, Property, Transaction, PlayerColor, BalanceHistoryPoint, GameConfig, NetworkPackets
    Services/     GameStorageService, MultipeerGameService
    Utilities/    AppTheme, CurrencyFormatter, HapticManager, SoundManager
    ViewModels/   GameViewModel (@Observable, @MainActor, single authoritative host state)
    Components/   Tactile3DButton
  Features/
    Splash/       SplashScreenView
    Lobby/        PlayfulLobbyView (entry mode picker: Host vs Client)
    Setup/        SetupView + 3-step setup components (InitialBalance, Players, Ready, PlayerSetupCard, ColorChip)
    Dashboard/    PlayfulMesaView (iPhone active table), GameDashboardView (iPad active table), cards & widgets
    DiceRoller/   DiceRollerView
    Properties/   PropertyCatalogView, PropertyCardView, QuickRentModalView
    Transactions/ TransactionModalView, TransactionHistoryView, TransactionRowView, GameChartsView
    Multiplayer/  MultiplayerHostModalView, PlayerPersonalWalletView, QRCodeGeneratorView, QRCodeScannerView
BancoImoTests/    XCTest unit tests for domain logic (GameViewModelTests, PropertyTests)
screens/          Stitch HTML reference screens for visual QA
scripts/          verify.sh (hygiene, build, XCTest, light/dark simulator screenshots)
docs/             Architecture, decisions, domain, workflow (outside source)
```

## Runtime topology

- **Root flow (`ContentView`)**: `SplashScreenView` → if `multipeerService.role == .client` → `PlayerPersonalWalletView`; else if `viewModel.isGameActive` → `horizontalSizeClass == .regular ? GameDashboardView : PlayfulMesaView`; else → `SetupView` (`PlayfulLobbyView` + 3-step setup).

| Device | Role | Responsibilities |
|---|---|---|
| iPad / standalone iPhone | `.host` (`Mesa Central`) | Owns `GameViewModel`, executes all financial/property mutations, persists to `UserDefaults`, broadcasts `GameSyncPacket` |
| Connected iPhone | `.client` (`Carteira Pessoal`) | Claims a player, renders `latestGamePacket`, sends `PlayerNetworkAction` intents to host; never mutates authoritative state |

Rules derived from the code:
- All mutations execute on the host; clients send intents only.
- Every state mutation triggers `saveToUserDefaults()` → `broadcastCurrentState()`.
- `GameViewModel` is the single source of truth on the host; `MultipeerGameService.shared` is the shared P2P singleton.

## Conventions

- **Money**: stored as `Decimal` (`Player.balance`, `Transaction.amount`, property prices/rents); displayed via `CurrencyFormatter`/`asCurrency`. **Do not convert to integer cents** — would require a migration across models, persistence, and packets.
- **Rules**: board data (`Property.defaultProperties()`, 28 properties) and `TransactionType` / `PropertyGroupType` / `PlayerColor` enums are fixed game rules, not white-label configuration.
- **Theme contrast**: `PlayfulPalette.ink` adapts to light ink in dark mode. On fixed bright/gold/yellow fills (`PlayfulPalette.gold`, `.yellowAccent`, `.yellow`), always use `PlayfulPalette.inkDeep`.
- **Language & headers**: user-visible strings and code/domain comments are in Brazilian Portuguese (`pt-BR`). Every `.swift` file retains its Xcode header (`//  FileName.swift` + `Created by`) and SwiftUI views include `#Preview`.
- **Testability**: keep `GameStorageServiceProtocol` injected so view-model logic stays unit-testable with a fake.

## Validation

Preferred wrapper:

```sh
./scripts/verify.sh hygiene   # git diff --check, required docs, Xcode headers, #Preview checks
./scripts/verify.sh quick     # hygiene + Simulator build
./scripts/verify.sh all       # hygiene + Simulator build + XCTest suite (14 tests)
./scripts/verify.sh visual    # build, launch, and capture dark + light screenshots in .build_derived/qa_shots/
```

Underlying `xcodebuild` commands:

```sh
xcodebuild -project BancoImo.xcodeproj -scheme BancoImo \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath .build_derived build

xcodebuild -project BancoImo.xcodeproj -scheme BancoImo \
  -destination 'platform=iOS Simulator,name=BancoImo Test iPhone 17' \
  -derivedDataPath .build_derived test
```

Use a concrete installed simulator for `test` (`SIMULATOR_NAME` or `SIMULATOR_ID` overrides `./scripts/verify.sh`; check `xcrun simctl list devices available` if needed). Last validated on 2026-12-27. `.build_derived` contains stale paths from a previous location (`/Users/kaua/Desktop/BancoImo`); harmless warnings, can be cleaned if needed.
