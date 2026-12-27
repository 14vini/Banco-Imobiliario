//
//  PropertyTests.swift
//  BancoImoTests
//
//  Created by Kaua on 26/12/26.
//

import XCTest
@testable import BancoImo

final class PropertyTests: XCTestCase {

    func testDefaultCatalogContains28Properties() {
        let properties = Property.defaultProperties()
        XCTAssertEqual(properties.count, 28)
        XCTAssertEqual(properties.filter(\.isCompany).count, 6)
        XCTAssertEqual(Set(properties.map(\.id)).count, 28)
    }

    func testBaseAndMonopolyRent() {
        let property = Property(
            name: "Av. Sumaré",
            group: .purple,
            price: 60,
            baseRent: 2,
            rentWithColorGroup: 4
        )

        XCTAssertEqual(property.calculateRent(), 2)
        XCTAssertEqual(property.calculateRent(hasMonopoly: true), 4)
    }

    func testHouseAndHotelRentTiers() {
        let property = Property(
            name: "Av. Paulista",
            group: .red,
            price: 240,
            houseCost: 150,
            baseRent: 20,
            rentWithColorGroup: 40,
            rentWith1House: 100,
            rentWith2Houses: 300,
            rentWith3Houses: 750,
            rentWith4Houses: 925,
            rentWithHotel: 1100
        )

        XCTAssertEqual(property.calculateRent(hasMonopoly: true), 40)
        for houses in 1...5 {
            var built = property
            built.housesCount = houses
            let expected: [Decimal] = [0, 100, 300, 750, 925, 1100]
            XCTAssertEqual(built.calculateRent(hasMonopoly: true), expected[houses])
        }
    }

    func testCompanyRentWithDiceAndOwnershipCount() {
        let company = Property(
            name: "Cia. de Eletricidade",
            group: .company,
            price: 150,
            houseCost: 0,
            baseRent: 50,
            rentWith1House: 100
        )

        XCTAssertEqual(company.calculateRent(ownedCompaniesCount: 1), 50)
        XCTAssertEqual(company.calculateRent(ownedCompaniesCount: 2), 100)
        XCTAssertEqual(company.calculateRent(diceSum: 7, ownedCompaniesCount: 1), 280)
        XCTAssertEqual(company.calculateRent(diceSum: 7, ownedCompaniesCount: 2), 700)
    }

    func testMortgagedPropertyPaysNoRent() {
        var property = Property(
            name: "Ipanema",
            group: .yellow,
            price: 260,
            baseRent: 22,
            rentWith1House: 110
        )
        property.housesCount = 1
        property.isMortgaged = true

        XCTAssertEqual(property.calculateRent(hasMonopoly: true), 0)
    }

    func testMortgageValuationAndHouseRefund() {
        let property = Property(
            name: "Rua 25 de Março",
            group: .lightBlue,
            price: 100,
            houseCost: 50,
            baseRent: 6
        )

        XCTAssertEqual(property.mortgageValue, 50)
        XCTAssertEqual(property.unmortgageCost, 55)
        XCTAssertEqual(property.houseSellRefund, 25)
        XCTAssertEqual(property.totalValuation, 100)

        var withHouses = property
        withHouses.ownerId = UUID()
        withHouses.housesCount = 2
        XCTAssertEqual(withHouses.totalValuation, 200)
        XCTAssertTrue(withHouses.canSellHouse)
        XCTAssertFalse(withHouses.canMortgage)

        withHouses.isMortgaged = true
        XCTAssertEqual(withHouses.totalValuation, 50)
    }
}
