//
//  SetupStepInitialBalanceView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Passo 1 do onboarding: saldo inicial por jogador com contador 3D e presets de tabuleiro.
struct SetupStepInitialBalanceView: View {
    @Bindable var viewModel: GameViewModel
    let onNext: () -> Void

    @State private var manualText: String = "1500"

    private let presets: [(amount: Decimal, caption: String)] = [
        (1000, "Personalizado"),
        (1500, "Padrão Clássico"),
        (2000, "Personalizado"),
        (2500, "Partida Rápida")
    ]

    var body: some View {
        ZStack {
            PlayfulStage.initialBalance.gradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 8)
                header.playfulEnter(delay: 0)
                Spacer(minLength: 8)
                stepContent.playfulEnter(delay: 0.07)
                Spacer(minLength: 8)
                PlayfulPrimaryCTA(title: "Avançar: Adicionar Jogadores") {
                    onNext()
                }
                .playfulEnter(delay: 0.14)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 18)
            .frame(maxWidth: 440)
        }
        .onAppear {
            manualText = "\(NSDecimalNumber(decimal: viewModel.initialBalance).intValue)"
        }
    }

    // MARK: - Cabeçalho

    private var header: some View {
        VStack(spacing: 8) {
            PlayfulPosterTitle(text: "SALDO INICIAL", size: 42)
            Text("Quanto cada jogador recebe do banco ao abrir a mesa.")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(PlayfulPalette.slateText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
        }
    }

    // MARK: - Contador e Presets

    private var stepContent: some View {
        VStack(spacing: 22) {
            VStack(spacing: 10) {
                ZStack {
                    Circle().fill(PlayfulPalette.gold)
                    Image(systemName: "banknote.fill")
                        .font(.system(size: 26, weight: .black))
                        .foregroundStyle(PlayfulPalette.inkDeep)
                }
                .frame(width: 56, height: 56)
                .overlay(Circle().stroke(Color.white, lineWidth: 4))
                .playful3DSurface(.white, cornerRadius: 28, depth: 4)

                Text("VALOR POR JOGADOR")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .tracking(1.2)
                    .foregroundStyle(PlayfulPalette.slateText)

                HStack(spacing: 16) {
                    PlayfulCircleButton(
                        systemImage: "minus",
                        accessibilityLabel: "Diminuir R$ 250"
                    ) {
                        adjustBalance(by: -250)
                    }

                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("R$")
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundStyle(PlayfulPalette.ink)
                        TextField("1500", text: $manualText)
                            .font(.system(size: 44, weight: .black, design: .rounded))
                            .foregroundStyle(PlayfulPalette.ink)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.center)
                            .monospacedDigit()
                            .frame(width: 150)
                            .onChange(of: manualText) { _, newValue in
                                let filtered = newValue.filter { "0123456789".contains($0) }
                                if filtered != newValue {
                                    manualText = filtered
                                }
                                if let value = Decimal(string: filtered), value >= 100 {
                                    viewModel.updateInitialBalance(value)
                                }
                            }
                    }
                    .shadow(
                        color: PlayfulPalette.adaptive(
                            light: Color.white.opacity(0.9),
                            dark: PlayfulPalette.inkDeep.opacity(0.75)
                        ),
                        radius: 0, x: 0, y: 3
                    )
                    .shadow(color: PlayfulPalette.goldDeep.opacity(0.22), radius: 10, x: 0, y: 7)

                    PlayfulCircleButton(
                        systemImage: "plus",
                        accessibilityLabel: "Aumentar R$ 250"
                    ) {
                        adjustBalance(by: 250)
                    }
                }
            }

            VStack(spacing: 12) {
                Text("Valores rápidos")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundStyle(PlayfulPalette.ink)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(presets, id: \.amount) { preset in
                        let isSelected = viewModel.initialBalance == preset.amount
                        Button {
                            SoundManager.play(.keypadTap)
                            HapticManager.selection()
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                viewModel.updateInitialBalance(preset.amount)
                                manualText = "\(NSDecimalNumber(decimal: preset.amount).intValue)"
                            }
                        } label: {
                            VStack(spacing: 2) {
                                Text(preset.amount.asCurrency)
                                    .font(.system(size: 18, weight: .heavy, design: .monospaced))
                                    .foregroundStyle(isSelected ? PlayfulPalette.yellowAccent : PlayfulPalette.ink)
                                Text(preset.caption)
                                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                                    .foregroundStyle(isSelected ? Color.white.opacity(0.8) : PlayfulPalette.slateText)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 58)
                        }
                        .buttonStyle(Playful3DButtonStyle(
                            kind: isSelected ? .dark : .white,
                            cornerRadius: 29,
                            depth: 3.5
                        ))
                        .accessibilityLabel("\(preset.amount.asCurrency), \(preset.caption)")
                    }
                }

                Text("Regra oficial recomenda R$ 1.500 por jogador.")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(PlayfulPalette.slateText)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private func adjustBalance(by delta: Decimal) {
        let next = max(100, viewModel.initialBalance + delta)
        viewModel.updateInitialBalance(next)
        manualText = "\(NSDecimalNumber(decimal: next).intValue)"
        SoundManager.play(.keypadTap)
        HapticManager.selection()
    }
}

#Preview {
    SetupStepInitialBalanceView(viewModel: GameViewModel(), onNext: {})
}
