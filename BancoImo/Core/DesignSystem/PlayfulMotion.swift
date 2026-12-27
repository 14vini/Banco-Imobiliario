//
//  PlayfulMotion.swift
//  BancoImo
//
//  Created by Kaua on 27/12/26.
//

import SwiftUI

/// Animações táteis do redesign Stitch (entrada escalonada, flutuação 3D, pop de saldo e rolagem de dados).
/// Todas respeitam a preferência do sistema de reduzir movimento.
enum PlayfulMotion {
    static let entrance = Animation.spring(response: 0.48, dampingFraction: 0.78)
    static let pop = Animation.spring(response: 0.22, dampingFraction: 0.62)
    static let spring = Animation.spring(response: 0.14, dampingFraction: 0.72)
    static let float = Animation.easeInOut(duration: 2.1).repeatForever(autoreverses: true)
}

// MARK: - Entrada Escalonada (appleEnter)

struct PlayfulEnterModifier: ViewModifier {
    let delay: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isVisible = false

    func body(content: Content) -> some View {
        content
            .opacity(reduceMotion ? 1 : (isVisible ? 1 : 0.85))
            .offset(y: reduceMotion ? 0 : (isVisible ? 0 : 10))
            .scaleEffect(reduceMotion ? 1 : (isVisible ? 1 : 0.985))
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(PlayfulMotion.entrance.delay(delay)) {
                    isVisible = true
                }
            }
    }
}

// MARK: - Flutuação 3D do Medalhão + Pulso da Sombra (tokenFloat3D / shadowPulse)

struct PlayfulFloat3DModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isFloating = false

    func body(content: Content) -> some View {
        content
            .offset(y: reduceMotion ? 0 : (isFloating ? -6 : 0))
            .scaleEffect(reduceMotion ? 1 : (isFloating ? 1.03 : 0.98))
            .rotationEffect(.degrees(reduceMotion ? 0 : (isFloating ? 2.5 : -2.5)))
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(PlayfulMotion.float) {
                    isFloating = true
                }
            }
    }
}

struct PlayfulShadowPulseModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isPulsing = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(reduceMotion ? 1 : (isPulsing ? 0.86 : 1))
            .opacity(reduceMotion ? 0.24 : (isPulsing ? 0.16 : 0.28))
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(PlayfulMotion.float) {
                    isPulsing = true
                }
            }
    }
}

// MARK: - Pop de Saldo (balancePop)

struct PlayfulBalancePopModifier<Value: Equatable>: ViewModifier {
    let trigger: Value
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isPopping = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(reduceMotion ? 1 : (isPopping ? 1.12 : 1))
            .onChange(of: trigger) { _, _ in
                guard !reduceMotion else { return }
                isPopping = true
                withAnimation(PlayfulMotion.pop) {
                    isPopping = false
                }
            }
    }
}

// MARK: - Tumble de Dados (diceTumble)

struct PlayfulDiceTumbleModifier: ViewModifier {
    let trigger: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var angle: Double = 0
    @State private var scale: CGFloat = 1

    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(angle))
            .scaleEffect(scale)
            .onChange(of: trigger) { _, _ in
                guard !reduceMotion else { return }
                angle = -18
                scale = 1.18
                withAnimation(.spring(response: 0.42, dampingFraction: 0.55)) {
                    angle = 16
                    scale = 1.14
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.6)) {
                        angle = -8
                        scale = 1.05
                    }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                    withAnimation(PlayfulMotion.spring) {
                        angle = 0
                        scale = 1
                    }
                }
            }
    }
}

// MARK: - Delta Flutuante (floatDelta)

struct PlayfulDeltaBadge: View {
    let amount: Decimal
    let isPositive: Bool
    let onDismiss: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false

    private var text: String {
        "\(isPositive ? "+" : "-")\(amount.asCurrency)"
    }

    var body: some View {
        Text(text)
            .font(.system(size: 14, weight: .black, design: .rounded))
            .foregroundStyle(isPositive ? PlayfulPalette.emerald : PlayfulPalette.crimson)
            .opacity(isShown ? 0 : 1)
            .offset(y: isShown ? -22 : 4)
            .scaleEffect(isShown ? 0.98 : 0.85)
            .onAppear {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.7).delay(0.25)) {
                    isShown = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + (reduceMotion ? 0.8 : 1.1)) {
                    onDismiss()
                }
            }
            .allowsHitTesting(false)
    }
}

extension View {
    /// Entrada escalonada tipo `appleEnter` do Stitch.
    func playfulEnter(delay: Double = 0) -> some View {
        modifier(PlayfulEnterModifier(delay: delay))
    }

    /// Medalhão flutuante 3D com leve rotação em Y e sombra pulsante sincronizada.
    func playfulFloat3D() -> some View {
        modifier(PlayfulFloat3DModifier())
    }

    /// Sombra elíptica que pulsa em sincronia com `playfulFloat3D`.
    func playfulShadowPulse() -> some View {
        modifier(PlayfulShadowPulseModifier())
    }

    /// Pop elástico quando o valor observado muda.
    func playfulBalancePop<Value: Equatable>(trigger: Value) -> some View {
        modifier(PlayfulBalancePopModifier(trigger: trigger))
    }

    /// Tumble de dados quando `trigger` avança.
    func playfulDiceTumble(trigger: Int) -> some View {
        modifier(PlayfulDiceTumbleModifier(trigger: trigger))
    }
}

#Preview {
    ZStack {
        PlayfulStage.mesa.gradient.ignoresSafeArea()
        VStack(spacing: 28) {
            Text("ANIMAÇÕES 3D")
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(PlayfulPalette.ink)
                .playfulEnter(delay: 0)
            PlayfulMedallion(initial: "L", color: .red, size: 72)
                .playfulFloat3D()
            Ellipse()
                .fill(PlayfulPalette.cobaltText.opacity(0.28))
                .frame(width: 54, height: 8)
                .playfulShadowPulse()
            Image(systemName: "dice.fill")
                .font(.system(size: 36))
                .foregroundStyle(PlayfulPalette.ink)
                .playfulDiceTumble(trigger: 1)
        }
    }
}
