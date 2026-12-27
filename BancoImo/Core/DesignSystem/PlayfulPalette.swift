//
//  PlayfulPalette.swift
//  BancoImo
//
//  Created by Kaua on 27/12/26.
//

import SwiftUI

/// Paleta do redesign Stitch: gradientes ensolarados, tinta de alto contraste e superfícies 3D extrudadas.
enum PlayfulPalette {
    // Tinta e neutros
    static let ink = Color(red: 0.059, green: 0.090, blue: 0.157)       // #0F172A
    static let inkDeep = Color(red: 0.008, green: 0.020, blue: 0.055)   // #020617
    static let extrusion = Color(red: 0.796, green: 0.839, blue: 0.882) // #CBD5E1
    static let slateBorder = Color(red: 0.863, green: 0.890, blue: 0.925)
    static let slateText = Color(red: 0.30, green: 0.35, blue: 0.44)
    static let cobaltText = Color(red: 0.11, green: 0.27, blue: 0.56)

    // Ações semânticas (face + profundidade)
    static let emerald = Color(red: 0.016, green: 0.475, blue: 0.353)   // #047857
    static let emeraldDeep = Color(red: 0.008, green: 0.32, blue: 0.24)
    static let gold = Color(red: 1.0, green: 0.78, blue: 0.18)
    static let goldDeep = Color(red: 0.706, green: 0.325, blue: 0.035)  // #B45309
    static let crimson = Color(red: 0.86, green: 0.16, blue: 0.22)
    static let crimsonDeep = Color(red: 0.60, green: 0.08, blue: 0.12)
    static let cobalt = Color(red: 0.14, green: 0.36, blue: 0.88)
    static let cobaltDeep = Color(red: 0.08, green: 0.22, blue: 0.60)
    static let limeAccent = Color(red: 0.86, green: 0.98, blue: 0.42)
    static let amberAccent = Color(red: 1.0, green: 0.76, blue: 0.30)
    static let yellowAccent = Color(red: 1.0, green: 0.86, blue: 0.20)
}

/// Cenário do fluxo Stitch; define o gradiente de fundo e o acento do passo ativo.
enum PlayfulStage: Sendable {
    case lobby
    case initialBalance
    case players
    case ready
    case mesa

    var gradient: LinearGradient {
        let top: Color
        let middle: Color
        switch self {
        case .lobby:
            top = Color(red: 0.99, green: 0.80, blue: 0.08)   // yellow-400
            middle = Color(red: 1.0, green: 0.98, blue: 0.76) // yellow-100
        case .initialBalance, .mesa:
            top = Color(red: 0.22, green: 0.74, blue: 0.97)   // sky-400
            middle = Color(red: 0.88, green: 0.95, blue: 0.99)// sky-100
        case .players:
            top = Color(red: 0.64, green: 0.90, blue: 0.21)   // lime-400
            middle = Color(red: 0.93, green: 0.99, blue: 0.80)// lime-100
        case .ready:
            top = Color(red: 0.98, green: 0.75, blue: 0.14)   // amber-400
            middle = Color(red: 0.99, green: 0.95, blue: 0.78)// amber-100
        }
        return LinearGradient(
            colors: [top, middle, .white],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    var stepAccent: Color {
        switch self {
        case .lobby: return PlayfulPalette.yellowAccent
        case .initialBalance, .mesa: return PlayfulPalette.yellowAccent
        case .players: return PlayfulPalette.limeAccent
        case .ready: return PlayfulPalette.amberAccent
        }
    }
}
