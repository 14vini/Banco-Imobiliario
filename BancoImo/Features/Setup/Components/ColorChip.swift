//
//  ColorChip.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Gema circular 3D para seleção da cor do peão no setup.
struct ColorChip: View {
    let color: PlayerColor
    let isSelected: Bool
    let isUsedByAnotherPlayer: Bool
    let onSelect: () -> Void

    private let size: CGFloat = 34

    var body: some View {
        Button {
            SoundManager.play(.buttonTap)
            HapticManager.selection()
            onSelect()
        } label: {
            ZStack {
                Circle()
                    .fill(isUsedByAnotherPlayer ? Color.gray.gradient : color.color.gradient)
                    .overlay(
                        Circle()
                            .strokeBorder(Color.white.opacity(0.45), lineWidth: 1.5)
                    )
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .black))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.25), radius: 1, x: 0, y: 1)
                } else if isUsedByAnotherPlayer {
                    Image(systemName: "person.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white.opacity(0.75))
                }
            }
            .frame(width: size, height: size)
            .overlay(
                Circle().stroke(isSelected ? PlayfulPalette.ink : Color.white, lineWidth: isSelected ? 2.5 : 2.5)
            )
            .playful3DSurface(.white, cornerRadius: size / 2, depth: isSelected ? 4 : 2.5)
            .opacity(isUsedByAnotherPlayer ? 0.55 : 1)
        }
        .buttonStyle(.plain)
        .disabled(isUsedByAnotherPlayer)
        .accessibilityLabel("Cor \(color.displayName)\(isSelected ? ", selecionada" : "")\(isUsedByAnotherPlayer ? ", já utilizada" : "")")
    }
}

#Preview {
    ZStack {
        PlayfulStage.players.gradient.ignoresSafeArea()
        HStack(spacing: 12) {
            ColorChip(color: .red, isSelected: true, isUsedByAnotherPlayer: false, onSelect: {})
            ColorChip(color: .blue, isSelected: false, isUsedByAnotherPlayer: true, onSelect: {})
            ColorChip(color: .green, isSelected: false, isUsedByAnotherPlayer: false, onSelect: {})
            ColorChip(color: .yellow, isSelected: false, isUsedByAnotherPlayer: false, onSelect: {})
        }
        .padding()
    }
}
