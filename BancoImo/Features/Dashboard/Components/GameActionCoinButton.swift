//
//  GameActionCoinButton.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Tipos semânticos de ação com acabamento 3D extrudado adaptativo (claro/escuro).
enum ActionCoinTheme {
    case green   // 🟢 Receber / Salário (+2.000)
    case coral   // 🔴 Pagar / Transferir
    case blue    // 🏢 Gestão de Imóveis & Títulos
    case yellow  // 🟡 Rolar Dados 3D
    case purple  // 🟣 Extrato & Gráficos
    case white   // ⚪ Neutro / Mais Opções
    
    var kind: Playful3DKind {
        switch self {
        case .green: return .emerald
        case .coral: return .crimson
        case .blue: return .cobalt
        case .yellow: return .gold
        case .purple: return .dark
        case .white: return .white
        }
    }
    
    var iconColor: Color {
        switch self {
        case .green, .coral, .blue:
            return .white
        case .yellow:
            return PlayfulPalette.inkDeep
        case .white:
            return PlayfulPalette.ink
        case .purple:
            return PlayfulPalette.yellowAccent
        }
    }
}

/// Botão de Ação em formato de Moeda 3D com anel claro, relevo suave e afundamento elástico ao toque.
struct GameActionCoinButton: View {
    let icon: String
    let label: String
    var theme: ActionCoinTheme = .yellow
    let action: () -> Void
    
    @State private var isPressed: Bool = false
    
    var coinSize: CGFloat = 56
    var depthAmount: CGFloat = 5.0
    
    var body: some View {
        Button(action: {
            SoundManager.play(.buttonTap)
            HapticManager.impact(.heavy)
            action()
        }) {
            VStack(spacing: 6) {
                ZStack(alignment: .bottom) {
                    // Sombra de Contato com o Cenário
                    Circle()
                        .fill(PlayfulPalette.inkDeep.opacity(isPressed ? 0.08 : 0.18))
                        .frame(width: coinSize + 2, height: coinSize)
                        .offset(y: depthAmount + (isPressed ? 1 : 3))
                        .blur(radius: isPressed ? 1.5 : 5)
                    
                    // Face Superior Cunhada (Afunda ao tocar com mola)
                    ZStack {
                        Circle()
                            .fill(theme.kind.face)
                            .frame(width: coinSize, height: coinSize)
                            .overlay(
                                Circle().strokeBorder(Color.white.opacity(0.5), lineWidth: 1.5)
                            )
                        
                        // Anel Interno de Relevo
                        Circle()
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.45),
                                        Color.white.opacity(0.08),
                                        Color.clear
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 1.8
                            )
                            .padding(2)
                        
                        // Efeito de Centro Rebaixado (Coin Well)
                        Circle()
                            .fill(Color.black.opacity(0.06))
                            .frame(width: coinSize * 0.72, height: coinSize * 0.72)
                        
                        // Ícone em Alto-Relevo
                        ZStack {
                            Image(systemName: icon)
                                .font(.system(size: coinSize * 0.38, weight: .black))
                                .foregroundStyle(Color.black.opacity(0.20))
                                .offset(y: 1.0)
                            
                            Image(systemName: icon)
                                .font(.system(size: coinSize * 0.38, weight: .black))
                                .foregroundStyle(theme.iconColor)
                        }
                    }
                    .playful3DSurface(.white, cornerRadius: coinSize / 2, depth: depthAmount)
                    .offset(y: isPressed ? depthAmount - 1.5 : -depthAmount)
                    .scaleEffect(isPressed ? 0.98 : 1.0)
                }
                .frame(width: coinSize, height: coinSize + depthAmount)
                
                Text(label)
                    .font(.system(size: 11.5, weight: .black, design: .rounded))
                    .foregroundStyle(PlayfulPalette.ink)
                    .shadow(
                        color: PlayfulPalette.adaptive(light: Color.white.opacity(0.9), dark: .clear),
                        radius: 2, x: 0, y: 1
                    )
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(CoinPressTrackingStyle(isPressed: $isPressed))
    }
}

/// Helper para rastrear clique suave com animação elástica
private struct CoinPressTrackingStyle: ButtonStyle {
    @Binding var isPressed: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { _, pressed in
                withAnimation(.spring(response: 0.12, dampingFraction: 0.55)) {
                    isPressed = pressed
                }
            }
    }
}

#Preview {
    ZStack {
        PlayfulStage.transactions.gradient.ignoresSafeArea()
        HStack(spacing: 14) {
            GameActionCoinButton(icon: "plus.circle.fill", label: "+2.000", theme: .green, action: {})
            GameActionCoinButton(icon: "dollarsign.arrow.circlepath", label: "Pagar", theme: .coral, action: {})
            GameActionCoinButton(icon: "die.face.5.fill", label: "Dados", theme: .yellow, action: {})
            GameActionCoinButton(icon: "chart.line.uptrend.xyaxis", label: "Extrato", theme: .purple, action: {})
        }
        .padding()
    }
}
