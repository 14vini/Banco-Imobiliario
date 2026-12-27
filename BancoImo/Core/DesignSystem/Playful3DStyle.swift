//
//  Playful3DStyle.swift
//  BancoImo
//
//  Created by Kaua on 27/12/26.
//

import SwiftUI

/// Tipos de superfície 3D tátil do redesign Stitch.
enum Playful3DKind: Sendable {
    case white
    case dark
    case emerald
    case gold
    case crimson
    case cobalt
    case yellow

    var face: Color {
        switch self {
        case .white: return PlayfulPalette.surface
        case .dark: return PlayfulPalette.darkSurface
        case .emerald: return PlayfulPalette.emerald
        case .gold: return PlayfulPalette.gold
        case .crimson: return PlayfulPalette.crimson
        case .cobalt: return PlayfulPalette.cobalt
        case .yellow: return PlayfulPalette.yellowAccent
        }
    }

    var depthColor: Color {
        switch self {
        case .white: return PlayfulPalette.extrusion
        case .dark: return PlayfulPalette.inkDeep
        case .emerald: return PlayfulPalette.emeraldDeep
        case .gold: return PlayfulPalette.goldDeep
        case .crimson: return PlayfulPalette.crimsonDeep
        case .cobalt: return PlayfulPalette.cobaltDeep
        case .yellow: return PlayfulPalette.goldDeep
        }
    }

    var border: Color? {
        self == .white ? PlayfulPalette.slateBorder : nil
    }

    var highlight: Color {
        switch self {
        case .dark: return Color.white.opacity(0.24)
        case .white: return PlayfulPalette.adaptive(light: Color.white.opacity(0.95),
                                                   dark: Color.white.opacity(0.10))
        default: return Color.white.opacity(0.45)
        }
    }
}

/// Estilo de botão com extrusão inferior, brilho interno superior e afundamento elástico ao toque.
struct Playful3DButtonStyle: ButtonStyle {
    let kind: Playful3DKind
    var cornerRadius: CGFloat = 999
    var depth: CGFloat = 4

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        let currentDepth = pressed ? max(1, depth - 3) : depth

        configuration.label
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(kind.face)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(kind.highlight, lineWidth: 1.4)
                            .padding(1)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(kind.border ?? .clear, lineWidth: 1)
                    )
            )
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(kind.depthColor)
                    .offset(y: currentDepth)
            )
            .offset(y: pressed ? depth - currentDepth : 0)
            .shadow(color: Color.black.opacity(0.14), radius: pressed ? 3 : depth * 2.2, x: 0, y: currentDepth * 1.5)
            .animation(.spring(response: 0.14, dampingFraction: 0.8), value: pressed)
    }
}

extension View {
    /// Aplica uma superfície 3D tátil sem alterar o conteúdo (para pills, medallions e painéis).
    func playful3DSurface(
        _ kind: Playful3DKind = .white,
        cornerRadius: CGFloat = 999,
        depth: CGFloat = 4
    ) -> some View {
        modifier(Playful3DSurfaceModifier(kind: kind, cornerRadius: cornerRadius, depth: depth))
    }
}

private struct Playful3DSurfaceModifier: ViewModifier {
    let kind: Playful3DKind
    let cornerRadius: CGFloat
    let depth: CGFloat

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(kind.face)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(kind.highlight, lineWidth: 1.4)
                            .padding(1)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(kind.border ?? .clear, lineWidth: 1)
                    )
            )
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(kind.depthColor)
                    .offset(y: depth)
            )
            .shadow(color: Color.black.opacity(0.12), radius: depth * 2, x: 0, y: depth * 1.4)
    }
}

/// Título pôster em caixa alta com relevo 3D em duas camadas (extrusão adaptativa + sombra quente).
struct PlayfulPosterTitle: View {
    let text: String
    var size: CGFloat = 50
    var ink: Color = .white

    private var bevelShadowColor: Color {
        if ink == .white {
            return PlayfulPalette.adaptive(
                light: PlayfulPalette.inkDeep.opacity(0.18),
                dark: PlayfulPalette.inkDeep.opacity(0.82)
            )
        } else {
            return PlayfulPalette.adaptive(
                light: Color.white.opacity(0.85),
                dark: PlayfulPalette.inkDeep.opacity(0.82)
            )
        }
    }

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: size, weight: .black, design: .rounded))
            .tracking(-0.8)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .foregroundStyle(ink)
            .shadow(color: bevelShadowColor, radius: 0, x: 0, y: 3)
            .shadow(color: PlayfulPalette.goldDeep.opacity(0.28), radius: 12, x: 0, y: 8)
    }
}

#Preview {
    ZStack {
        PlayfulStage.lobby.gradient.ignoresSafeArea()
        VStack(spacing: 22) {
            PlayfulPosterTitle(text: "BANCOIMO!", size: 56)
            HStack(spacing: 12) {
                Button("Branco") {}
                    .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 18))
                    .padding(.horizontal, 16)
                    .frame(height: 44)
                Button("Escuro") {}
                    .buttonStyle(Playful3DButtonStyle(kind: .dark, cornerRadius: 18))
                    .padding(.horizontal, 16)
                    .frame(height: 44)
            }
            .foregroundStyle(PlayfulPalette.ink)
            Button("COMEÇAR PARTIDA") {}
                .buttonStyle(Playful3DButtonStyle(kind: .emerald))
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .padding(.horizontal, 24)
        }
    }
}
