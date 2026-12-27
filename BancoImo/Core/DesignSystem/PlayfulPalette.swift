//
//  PlayfulPalette.swift
//  BancoImo
//
//  Created by Kaua on 27/12/26.
//

import SwiftUI

/// Paleta adaptativa (claro/escuro) do redesign Stitch: gradientes ensolarados/noturnos,
/// tinta de alto contraste e superfícies 3D extrudadas.
enum PlayfulPalette {
    // Tinta e neutros adaptativos
    static var ink: Color {
        adaptive(light: Color(red: 0.059, green: 0.090, blue: 0.157), // #0F172A
                 dark: Color(red: 0.960, green: 0.969, blue: 0.988)) // #F5F7FC
    }
    static var inkDeep: Color {
        adaptive(light: Color(red: 0.008, green: 0.020, blue: 0.055), // #020617
                 dark: Color(red: 0.008, green: 0.020, blue: 0.055))
    }
    static var extrusion: Color {
        adaptive(light: Color(red: 0.796, green: 0.839, blue: 0.882), // #CBD5E1
                 dark: Color(red: 0.020, green: 0.035, blue: 0.070))  // #050912
    }
    static var slateBorder: Color {
        adaptive(light: Color(red: 0.863, green: 0.890, blue: 0.925),
                 dark: Color(red: 0.180, green: 0.235, blue: 0.330))
    }
    static var slateText: Color {
        adaptive(light: Color(red: 0.30, green: 0.35, blue: 0.44),
                 dark: Color(red: 0.72, green: 0.77, blue: 0.85))
    }
    static var cobaltText: Color {
        adaptive(light: Color(red: 0.11, green: 0.27, blue: 0.56),
                 dark: Color(red: 0.55, green: 0.76, blue: 1.0))
    }
    /// Superfície clara das pílulas 3D (branco no claro, ardósia elevada no escuro).
    static var surface: Color {
        adaptive(light: .white, dark: Color(red: 0.122, green: 0.162, blue: 0.235)) // #1F293C
    }
    /// Superfície escura das pílulas CTA (tinta no claro, quase-preto elevado no escuro).
    static var darkSurface: Color {
        adaptive(light: Color(red: 0.059, green: 0.090, blue: 0.157),
                 dark: Color(red: 0.055, green: 0.078, blue: 0.130))
    }

    // Ações semânticas (estáveis em ambos os temas)
    static let emerald = Color(red: 0.016, green: 0.475, blue: 0.353)
    static let emeraldDeep = Color(red: 0.008, green: 0.32, blue: 0.24)
    static let gold = Color(red: 1.0, green: 0.78, blue: 0.18)
    static let goldDeep = Color(red: 0.706, green: 0.325, blue: 0.035)
    static let crimson = Color(red: 0.86, green: 0.16, blue: 0.22)
    static let crimsonDeep = Color(red: 0.60, green: 0.08, blue: 0.12)
    static let cobalt = Color(red: 0.14, green: 0.36, blue: 0.88)
    static let cobaltDeep = Color(red: 0.08, green: 0.22, blue: 0.60)
    static let limeAccent = Color(red: 0.86, green: 0.98, blue: 0.42)
    static let amberAccent = Color(red: 1.0, green: 0.76, blue: 0.30)
    static let yellowAccent = Color(red: 1.0, green: 0.86, blue: 0.20)

    /// Resolve uma cor para o trait de interface atual.
    static func adaptive(light: Color, dark: Color) -> Color {
        Color(uiColor: UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(dark)
                : UIColor(light)
        })
    }
}

/// Cenário do fluxo Stitch; define o gradiente adaptativo de fundo e o acento do passo ativo.
enum PlayfulStage: Sendable {
    case lobby
    case initialBalance
    case players
    case ready
    case mesa
    case splash
    case utility
    case properties
    case transactions
    case social

    var gradient: LinearGradient {
        let top: Color
        let middle: Color
        let bottom: Color
        switch self {
        case .lobby:
            top = PlayfulPalette.adaptive(light: Color(red: 0.99, green: 0.80, blue: 0.08),
                                          dark: Color(red: 0.36, green: 0.23, blue: 0.05))
            middle = PlayfulPalette.adaptive(light: Color(red: 1.0, green: 0.98, blue: 0.76),
                                             dark: Color(red: 0.11, green: 0.10, blue: 0.12))
            bottom = PlayfulPalette.adaptive(light: .white, dark: Color(red: 0.055, green: 0.075, blue: 0.12))
        case .initialBalance, .mesa:
            top = PlayfulPalette.adaptive(light: Color(red: 0.22, green: 0.74, blue: 0.97),
                                          dark: Color(red: 0.05, green: 0.22, blue: 0.36))
            middle = PlayfulPalette.adaptive(light: Color(red: 0.88, green: 0.95, blue: 0.99),
                                             dark: Color(red: 0.07, green: 0.11, blue: 0.19))
            bottom = PlayfulPalette.adaptive(light: .white, dark: Color(red: 0.055, green: 0.075, blue: 0.12))
        case .players:
            top = PlayfulPalette.adaptive(light: Color(red: 0.64, green: 0.90, blue: 0.21),
                                          dark: Color(red: 0.14, green: 0.26, blue: 0.08))
            middle = PlayfulPalette.adaptive(light: Color(red: 0.93, green: 0.99, blue: 0.80),
                                             dark: Color(red: 0.08, green: 0.12, blue: 0.12))
            bottom = PlayfulPalette.adaptive(light: .white, dark: Color(red: 0.055, green: 0.075, blue: 0.12))
        case .ready:
            top = PlayfulPalette.adaptive(light: Color(red: 0.98, green: 0.75, blue: 0.14),
                                          dark: Color(red: 0.34, green: 0.20, blue: 0.04))
            middle = PlayfulPalette.adaptive(light: Color(red: 0.99, green: 0.95, blue: 0.78),
                                             dark: Color(red: 0.11, green: 0.10, blue: 0.11))
            bottom = PlayfulPalette.adaptive(light: .white, dark: Color(red: 0.055, green: 0.075, blue: 0.12))
        case .splash:
            top = PlayfulPalette.adaptive(light: Color(red: 0.08, green: 0.10, blue: 0.17),
                                          dark: Color(red: 0.04, green: 0.05, blue: 0.09))
            middle = PlayfulPalette.adaptive(light: Color(red: 0.14, green: 0.18, blue: 0.30),
                                             dark: Color(red: 0.06, green: 0.08, blue: 0.14))
            bottom = top
        case .utility, .properties, .transactions, .social:
            top = PlayfulPalette.adaptive(light: Color(red: 0.44, green: 0.55, blue: 0.90),
                                          dark: Color(red: 0.10, green: 0.14, blue: 0.28))
            middle = PlayfulPalette.adaptive(light: Color(red: 0.78, green: 0.83, blue: 0.98),
                                             dark: Color(red: 0.07, green: 0.10, blue: 0.18))
            bottom = PlayfulPalette.adaptive(light: .white, dark: Color(red: 0.055, green: 0.075, blue: 0.12))
        }
        return LinearGradient(colors: [top, middle, bottom], startPoint: .top, endPoint: .bottom)
    }

    var stepAccent: Color {
        switch self {
        case .lobby, .initialBalance, .mesa, .properties: return PlayfulPalette.yellowAccent
        case .players: return PlayfulPalette.limeAccent
        case .ready, .transactions: return PlayfulPalette.amberAccent
        case .splash, .utility, .social: return PlayfulPalette.limeAccent
        }
    }
}
