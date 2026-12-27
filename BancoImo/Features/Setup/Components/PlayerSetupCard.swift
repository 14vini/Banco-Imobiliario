//
//  PlayerSetupCard.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Pílula 3D de jogador no setup, com medallhão do peão e ação de remoção.
struct PlayerSetupCard: View {
    let player: Player
    var isHost: Bool = false
    var onSetHost: (() -> Void)? = nil
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button {
                onSetHost?()
            } label: {
                PlayfulMedallion(
                    initial: String(player.name.prefix(1)).uppercased(),
                    color: player.color.color,
                    size: 40
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Definir \(player.name) como anfitrião")

            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 6) {
                    Text(player.name)
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundStyle(PlayfulPalette.ink)
                        .lineLimit(1)

                    if isHost {
                        HStack(spacing: 2) {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 8))
                            Text("ANFITRIÃO")
                                .font(.system(size: 8, weight: .black))
                        }
                        .foregroundStyle(PlayfulPalette.yellowAccent)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(PlayfulPalette.darkSurface)
                        .clipShape(Capsule())
                    }
                }

                Text(player.balance.asCurrency)
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(PlayfulPalette.slateText)
            }

            Spacer()

            Button {
                SoundManager.play(.buttonTap)
                HapticManager.impact(.light)
                onDelete()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .black))
                    .foregroundStyle(PlayfulPalette.ink)
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 16, depth: 2.5))
            .accessibilityLabel("Remover jogador \(player.name)")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .playful3DSurface(.white, cornerRadius: 999, depth: 3.5)
    }
}

#Preview {
    ZStack {
        PlayfulStage.players.gradient.ignoresSafeArea()
        VStack(spacing: 12) {
            PlayerSetupCard(
                player: Player(name: "Lucas", balance: 2000, color: .red),
                isHost: true,
                onDelete: {}
            )
            PlayerSetupCard(
                player: Player(name: "Mariana", balance: 2000, color: .blue),
                onDelete: {}
            )
        }
        .padding()
    }
}
