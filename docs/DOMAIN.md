# Domain — Banco Imobiliário (BancoImo)

> Validated: 2026-12-26 · Source: `Core/Models/*`, `Core/ViewModels/GameViewModel.swift` · Confidence: high

## Core entities

| Entity | Key fields | Notes |
|---|---|---|
| `Player` | `id`, `name`, `balance: Decimal`, `color: PlayerColor`, `isBankrupt` | 2–8 players; unique case-insensitive names |
| `Property` | `id`, `name`, `group: PropertyGroupType`, prices/rents, `ownerId?`, `housesCount` (0–5), `isMortgaged` | 28 defaults: 22 neighborhood + 6 utility companies |
| `Transaction` | `type: TransactionType`, `amount`, sender/receiver snapshots, property metadata | Append-only history, newest first (`transactions[0]`) |
| `GameConfig` | Full snapshot + settings + `elapsedTime` | Persisted as JSON in `UserDefaults` (`banco_imo_game_state_v1`) |
| `GameSyncPacket` | Full state snapshot | Host → clients over Multipeer |
| `PlayerNetworkAction` | 14 typed intents | Clients → host |

## Business rules (implemented)

- **Initial balance**: configurable (`min 100`, default 1500); applied to all players during setup.
- **Salary**: +2000 when passing Start; logged as `.salary`.
- **Rent** (`Property.calculateRent`): mortgaged → 0; houses 1–4 / hotel (5) use tiered rents; 0 houses uses `rentWithColorGroup` if owner holds the whole group (except `.company`), else `baseRent`; companies multiply dice sum by 4 (1 owned) or 10 (2+ owned).
- **Monopoly**: all properties of a non-company group owned by the same player.
- **Buildings**: houses 1–4 cost `houseCost`, hotel is 5; sell refunds `houseCost / 2`; companies cannot build; must sell all houses before mortgaging.
- **Mortgage / unmortgage**: mortgage pays `price / 2`; unmortgage costs `mortgageValue * 1.1` (+10% interest).
- **Net worth**: `balance + Σ property.totalValuation` (mortgaged property valued at `mortgageValue`).
- **Undo**: `undoLastTransaction()` reverses only the top transaction's balance/property effects and removes it from history; no multi-level undo.
- **Dice**: 2 dice, 3 consecutive doubles → jail banner; visual/haptic effect only (no board position state).
- **Bankruptcy**: toggled manually; does not trigger automatic asset liquidation.

## Privacy / PII

- No accounts, analytics, or network transmission beyond local P2P.
- Only player names and device display names are stored locally and broadcast on the LAN.
