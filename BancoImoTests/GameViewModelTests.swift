//
//  GameViewModelTests.swift
//  BancoImoTests
//
//  Created by Kaua on 26/12/26.
//

import XCTest
@testable import BancoImo

@MainActor
final class GameViewModelTests: XCTestCase {

    private final class InMemoryStorage: GameStorageServiceProtocol {
        var saved: GameConfig?
        private(set) var saveCount = 0

        func save(config: GameConfig) throws {
            saved = config
            saveCount += 1
        }

        func load() -> GameConfig? { saved }

        func clear() {
            saved = nil
        }
    }

    private var storage: InMemoryStorage!
    private var sut: GameViewModel!

    override func setUp() {
        super.setUp()
        storage = InMemoryStorage()
        sut = GameViewModel(storageService: storage)
        MultipeerGameService.shared.stopAllServices()
    }

    override func tearDown() {
        sut.stopTimer()
        MultipeerGameService.shared.stopAllServices()
        sut = nil
        storage = nil
        super.tearDown()
    }

    private func addTwoPlayers() -> (UUID, UUID) {
        XCTAssertTrue(sut.addPlayer(name: "Ana", color: .red))
        XCTAssertTrue(sut.addPlayer(name: "Bia", color: .blue))
        return (sut.players[0].id, sut.players[1].id)
    }

    func testAddPlayerValidationAndUniqueColors() {
        let (ana, bia) = addTwoPlayers()
        XCTAssertEqual(sut.players.count, 2)
        XCTAssertEqual(sut.players[0].color, .red)
        XCTAssertEqual(sut.players[1].color, .blue)
        XCTAssertEqual(sut.hostPlayerId, ana)
        XCTAssertFalse(sut.addPlayer(name: "   "))
        XCTAssertFalse(sut.addPlayer(name: "ana"))
        XCTAssertNotNil(sut.errorMessage)

        for index in 3...8 {
            XCTAssertTrue(sut.addPlayer(name: "Jogador \(index)"))
        }
        XCTAssertFalse(sut.addPlayer(name: "Jogador 9"))
        XCTAssertEqual(Set(sut.players.map(\.color)).count, 8)
        XCTAssertEqual(Set(sut.players.map(\.id)).count, 8)
        XCTAssertTrue(sut.players.contains { $0.id == bia })
    }

    func testSalaryTransferAndUndoConserveMoney() {
        let (ana, bia) = addTwoPlayers()
        sut.receiveSalary(for: ana, amount: 2000)
        XCTAssertEqual(sut.players[0].balance, 3500)
        XCTAssertEqual(sut.totalMoneyInCirculation, 5000)

        XCTAssertTrue(sut.transferMoney(from: ana, to: bia, amount: 300))
        XCTAssertEqual(sut.players[0].balance, 3200)
        XCTAssertEqual(sut.players[1].balance, 1800)
        XCTAssertEqual(sut.totalMoneyInCirculation, 5000)

        sut.undoLastTransaction()
        XCTAssertEqual(sut.players[0].balance, 3500)
        XCTAssertEqual(sut.players[1].balance, 1500)

        sut.undoLastTransaction()
        XCTAssertEqual(sut.players[0].balance, 1500)
        XCTAssertTrue(sut.transactions.isEmpty)
        XCTAssertFalse(sut.canUndo)
    }

    func testBuyPropertyAndUndoRestoresState() {
        let (ana, _) = addTwoPlayers()
        guard let prop = sut.properties.first(where: { $0.name == "Av. Sumaré" }) else {
            return XCTFail("Av. Sumaré not found in default catalog")
        }

        XCTAssertTrue(sut.buyProperty(propertyId: prop.id, by: ana))
        XCTAssertEqual(sut.players[0].balance, 1440)
        XCTAssertEqual(sut.properties.first(where: { $0.id == prop.id })?.ownerId, ana)
        XCTAssertFalse(sut.buyProperty(propertyId: prop.id, by: ana))

        sut.undoLastTransaction()
        XCTAssertEqual(sut.players[0].balance, 1500)
        XCTAssertNil(sut.properties.first(where: { $0.id == prop.id })?.ownerId)
    }

    func testPurchaseRejectsInsufficientFunds() {
        let (ana, _) = addTwoPlayers()
        guard let prop = sut.properties.first(where: { $0.name == "Av. Atlântica" }) else {
            return XCTFail("Av. Atlântica not found in default catalog")
        }
        sut.players[0].balance = 10
        let transactionCount = sut.transactions.count

        XCTAssertFalse(sut.buyProperty(propertyId: prop.id, by: ana))
        XCTAssertEqual(sut.players[0].balance, 10)
        XCTAssertNil(sut.properties.first(where: { $0.id == prop.id })?.ownerId)
        XCTAssertEqual(sut.transactions.count, transactionCount)
    }

    func testBuildSellHouseAndMortgageUnmortgageFlow() {
        let (ana, _) = addTwoPlayers()
        guard let prop = sut.properties.first(where: { $0.name == "Av. Sumaré" }) else {
            return XCTFail("Av. Sumaré not found in default catalog")
        }
        XCTAssertTrue(sut.buyProperty(propertyId: prop.id, by: ana))
        XCTAssertEqual(sut.players[0].balance, 1440)

        XCTAssertTrue(sut.buildHouse(propertyId: prop.id))
        XCTAssertEqual(sut.properties.first(where: { $0.id == prop.id })?.housesCount, 1)
        XCTAssertEqual(sut.players[0].balance, 1390) // houseCost 50

        XCTAssertTrue(sut.sellHouse(propertyId: prop.id))
        XCTAssertEqual(sut.properties.first(where: { $0.id == prop.id })?.housesCount, 0)
        XCTAssertEqual(sut.players[0].balance, 1415) // refund 25

        XCTAssertTrue(sut.mortgageProperty(propertyId: prop.id))
        XCTAssertTrue(sut.properties.first(where: { $0.id == prop.id })?.isMortgaged == true)
        XCTAssertEqual(sut.players[0].balance, 1445) // mortgage 30

        XCTAssertFalse(sut.chargeRent(propertyId: prop.id, paidBy: sut.players[1].id))

        XCTAssertTrue(sut.unmortgageProperty(propertyId: prop.id))
        XCTAssertFalse(sut.properties.first(where: { $0.id == prop.id })?.isMortgaged == true)
        XCTAssertEqual(sut.players[0].balance, 1412) // 30 * 1.1 = 33
    }

    func testChargeRentUsesMonopolyMultiplier() {
        let (ana, bia) = addTwoPlayers()
        let purple = sut.properties.filter { $0.group == .purple }
        XCTAssertEqual(purple.count, 2)
        purple.forEach { XCTAssertTrue(sut.buyProperty(propertyId: $0.id, by: ana)) }
        XCTAssertTrue(sut.hasMonopoly(for: .purple, playerId: ana))

        let target = purple[0]
        XCTAssertTrue(sut.chargeRent(propertyId: target.id, paidBy: bia))
        XCTAssertEqual(sut.players[1].balance, 1496) // 2 * 2
        XCTAssertEqual(sut.players[0].balance, 1384) // 1500 - 120 + 4

        sut.undoLastTransaction()
        if let index = sut.properties.firstIndex(where: { $0.id == purple[1].id }) {
            sut.properties[index].ownerId = nil
        }
        XCTAssertFalse(sut.hasMonopoly(for: .purple, playerId: ana))
        XCTAssertTrue(sut.chargeRent(propertyId: target.id, paidBy: bia))
        XCTAssertEqual(sut.players[1].balance, 1498) // base 2
    }

    func testCalculateBalanceHistoryReplaysTransactions() {
        let (ana, bia) = addTwoPlayers()
        sut.startGame()
        XCTAssertEqual(sut.calculateBalanceHistory().count, 2) // only "Início" step

        sut.receiveSalary(for: ana, amount: 2000)
        XCTAssertTrue(sut.transferMoney(from: ana, to: bia, amount: 500))

        let points = sut.calculateBalanceHistory()
        XCTAssertEqual(points.count, 6) // 3 steps x 2 players
        let anaPoints = points.filter { $0.playerId == ana }.sorted { $0.stepIndex < $1.stepIndex }
        let biaPoints = points.filter { $0.playerId == bia }.sorted { $0.stepIndex < $1.stepIndex }
        XCTAssertEqual(anaPoints.map(\.balance), [1500, 3500, 3000])
        XCTAssertEqual(biaPoints.map(\.balance), [1500, 1500, 2000])
    }

    func testStorageRoundTripPersistsGameConfig() throws {
        let suiteName = "com.bancoimo.tests.\(UUID().uuidString)"
        guard let userDefaults = UserDefaults(suiteName: suiteName) else {
            return XCTFail("Unable to create isolated UserDefaults suite")
        }
        defer { userDefaults.removePersistentDomain(forName: suiteName) }

        let service = UserDefaultsGameStorageService(userDefaults: userDefaults, storageKey: "test_state")
        let (ana, _) = addTwoPlayers()
        let config = GameConfig(
            initialBalance: sut.initialBalance,
            players: sut.players,
            transactions: sut.transactions,
            properties: sut.properties,
            isGameActive: true,
            elapsedTime: 42,
            updatedAt: Date(timeIntervalSince1970: 1_700_000_000)
        )

        try service.save(config: config)
        let loaded = try XCTUnwrap(service.load())
        XCTAssertEqual(loaded.players.count, 2)
        XCTAssertEqual(loaded.players[0].id, ana)
        XCTAssertEqual(loaded.properties.count, 28)
        XCTAssertEqual(loaded.elapsedTime, 42)
        XCTAssertTrue(loaded.isGameActive)
        XCTAssertEqual(loaded, config)
    }
}
