//
//  UndoToastView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Banner/Toast flutuante que notifica os jogadores na mesa quando uma ação foi desfeita com sucesso.
struct UndoToastView: View {
    let message: String
    let onDismiss: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(PlayfulPalette.gold)
                    .frame(width: 32, height: 32)
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.6), lineWidth: 1.5))
                
                Image(systemName: "arrow.uturn.backward")
                    .font(.system(size: 14, weight: .black))
                    .foregroundStyle(PlayfulPalette.inkDeep)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("AÇÃO DESFEITA")
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundStyle(PlayfulPalette.yellowAccent)
                    .tracking(0.5)
                
                Text(message)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(2)
            }
            
            Spacer(minLength: 8)
            
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white.opacity(0.85))
                    .frame(width: 24, height: 24)
                    .background(Color.white.opacity(0.14))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Fechar aviso")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .padding(.horizontal, 24)
        .playful3DSurface(.dark, cornerRadius: 22, depth: 4)
        .transition(.asymmetric(
            insertion: .move(edge: .top).combined(with: .opacity).combined(with: .scale(scale: 0.95)),
            removal: .move(edge: .top).combined(with: .opacity)
        ))
    }
}

#Preview {
    ZStack {
        PlayfulStage.splash.gradient.ignoresSafeArea()
        UndoToastView(
            message: "Passou pelo Início (+R$ 2.000)",
            onDismiss: {}
        )
    }
}
