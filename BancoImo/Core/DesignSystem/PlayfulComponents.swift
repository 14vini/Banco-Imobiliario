//
//  PlayfulComponents.swift
//  BancoImo
//
//  Created by Kaua on 27/12/26.
//

import SwiftUI

/// Botão circular 3D flutuante usado nos cantos das telas do fluxo Stitch.
struct PlayfulCircleButton: View {
    let systemImage: String
    let accessibilityLabel: String
    var kind: Playful3DKind = .white
    var size: CGFloat = 40
    var foreground: Color = PlayfulPalette.ink
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button {
            SoundManager.play(.buttonTap)
            HapticManager.impact(.light)
            action()
        } label: {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(foreground)
                .frame(width: size, height: size)
        }
        .buttonStyle(Playful3DButtonStyle(kind: isEnabled ? kind : .white, cornerRadius: size / 2, depth: isEnabled ? 4 : 2))
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.5)
        .accessibilityLabel(accessibilityLabel)
    }
}

/// Indicador de progresso em pílula 3D com o passo ativo em destaque.
struct PlayfulStepIndicator: View {
    let currentStep: Int
    let titles: [String]
    let accent: Color

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Array(titles.enumerated()), id: \.offset) { index, title in
                let step = index + 1
                let isCurrent = step == currentStep
                if isCurrent {
                    Text("\(step) \(title)")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundStyle(accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(PlayfulPalette.darkSurface)
                        .clipShape(Capsule())
                } else {
                    Text("\(step)")
                        .font(.system(size: 12, weight: .heavy, design: .monospaced))
                        .foregroundStyle(step < currentStep ? PlayfulPalette.ink : PlayfulPalette.slateText)
                        .frame(width: 24, height: 24)
                }
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 5)
        .playful3DSurface(.white, depth: 3)
    }
}

/// CTA principal em pílula 3D de largura total.
struct PlayfulPrimaryCTA: View {
    let title: String
    var icon: String = "arrow.right"
    var kind: Playful3DKind = .dark
    var titleColor: Color = .white
    var iconColor: Color = PlayfulPalette.yellowAccent
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button {
            guard isEnabled else { return }
            SoundManager.play(.buttonTap)
            HapticManager.impact(.medium)
            action()
        } label: {
            HStack(spacing: 10) {
                Text(title)
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .black))
                    .foregroundStyle(iconColor)
            }
            .foregroundStyle(isEnabled ? titleColor : PlayfulPalette.slateText)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .padding(.horizontal, 18)
        }
        .buttonStyle(Playful3DButtonStyle(
            kind: isEnabled ? kind : .white,
            depth: isEnabled ? 4.5 : 2
        ))
        .disabled(!isEnabled)
        .accessibilityLabel(title)
    }
}

/// Medallhão 3D de peão com anel branco e inicial do jogador.
struct PlayfulMedallion: View {
    let initial: String
    let color: Color
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            Circle()
                .fill(color.gradient)
                .overlay(
                    Circle().strokeBorder(Color.white.opacity(0.45), lineWidth: 1.5)
                )
            Text(initial)
                .font(.system(size: size * 0.42, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.18), radius: 1, x: 0, y: 1)
        }
        .frame(width: size, height: size)
        .overlay(Circle().stroke(Color.white, lineWidth: 3))
        .playful3DSurface(.white, cornerRadius: size / 2, depth: 5)
    }
}

/// Linha de configuração em pílula 3D com interruptor esmeralda.
struct PlayfulTogglePill: View {
    let systemImage: String
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(PlayfulPalette.darkSurface)
                Image(systemName: systemImage)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(PlayfulPalette.yellowAccent)
            }
            .frame(width: 32, height: 32)
            .overlay(Circle().stroke(Color.white, lineWidth: 2))

            Text(title)
                .font(.system(size: 15, weight: .heavy, design: .rounded))
                .foregroundStyle(PlayfulPalette.ink)

            Spacer()

            Toggle(title, isOn: $isOn)
                .tint(PlayfulPalette.emerald)
                .labelsHidden()
                .accessibilityLabel(title)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .playful3DSurface(.white, cornerRadius: 24, depth: 3.5)
    }
}

/// Pílula de feedback flutuante escura.
struct PlayfulToastPill: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.system(size: 12, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .frame(maxWidth: 340)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .playful3DSurface(.dark, depth: 3)
    }
}

#Preview {
    ZStack {
        PlayfulStage.players.gradient.ignoresSafeArea()
        VStack(spacing: 18) {
            PlayfulStepIndicator(currentStep: 2, titles: ["Saldo", "Amigos", "Iniciar"], accent: PlayfulPalette.limeAccent)
            PlayfulPosterTitle(text: "MONTE A MESA", size: 42)
            HStack(spacing: 14) {
                PlayfulCircleButton(systemImage: "arrow.backward", accessibilityLabel: "Voltar") {}
                PlayfulMedallion(initial: "L", color: .red)
                PlayfulMedallion(initial: "M", color: .blue)
            }
            PlayfulTogglePill(systemImage: "speaker.wave.2.fill", title: "Efeitos Sonoros", isOn: .constant(true))
            PlayfulPrimaryCTA(title: "Avançar: Ajustes da Mesa") {}
        }
        .padding()
    }
}
