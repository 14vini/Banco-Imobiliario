//
//  SplashScreenView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

struct SplashScreenView: View {
    let onFinished: () -> Void
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    // Animações de entrada e ambiente
    @State private var isVisible: Bool = false
    @State private var ambientGlow: Bool = false
    @State private var cardTiltY: Double = -18.0
    @State private var cardFloatOffset: CGFloat = 0.0
    
    // Controle de progresso
    @State private var currentStepIndex: Int = 0
    
    private let steps: [LoadingStep] = [
        .init(title: "Configurando regras da partida", duration: 0.45),
        .init(title: "Distribuindo saldo inicial", duration: 0.50),
        .init(title: "Preparando a mesa de jogo", duration: 0.45),
        .init(title: "Tudo pronto!", duration: 0.30)
    ]
    
    var body: some View {
        ZStack {
            // MARK: - 1. Palco Noturno Adaptativo com Iluminação Ambiente
            PlayfulStage.splash.gradient
                .ignoresSafeArea()
            
            RadialGradient(
                colors: [
                    PlayfulPalette.cobalt.opacity(ambientGlow ? 0.28 : 0.14),
                    Color.clear
                ],
                center: .top,
                startRadius: 20,
                endRadius: 520
            )
            .ignoresSafeArea()
            .animation(
                reduceMotion ? .none : .easeInOut(duration: 2.5).repeatForever(autoreverses: true),
                value: ambientGlow
            )
            
            VStack(spacing: 0) {
                Spacer(minLength: 24)
                
                // MARK: - 2. Cluster de Peões e Dado 3D Flutuante
                PremiumCardEmblem()
                    .offset(y: cardFloatOffset)
                    .rotation3DEffect(
                        .degrees(reduceMotion ? 0 : cardTiltY),
                        axis: (x: 0.1, y: 1.0, z: 0.0),
                        perspective: 0.5
                    )
                    .scaleEffect(isVisible ? 1.0 : 0.82)
                    .opacity(isVisible ? 1.0 : 0.0)
                    .padding(.bottom, 32)
                
                // MARK: - 3. Identidade Pôster
                VStack(spacing: 10) {
                    PlayfulPosterTitle(text: "BANCOIMO!", size: 56)
                    
                    Text("BANCO IMOBILIÁRIO • Edição Executiva")
                        .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                        .tracking(1.2)
                        .foregroundStyle(PlayfulPalette.yellowAccent.opacity(0.9))
                }
                .opacity(isVisible ? 1.0 : 0.0)
                .offset(y: isVisible ? 0 : 12)
                
                Spacer()
                
                // MARK: - 4. Indicador de Etapas Segmentado
                VStack(spacing: 16) {
                    HStack(spacing: 6) {
                        ForEach(0..<steps.count, id: \.self) { index in
                            Capsule()
                                .fill(
                                    index <= currentStepIndex
                                        ? PlayfulPalette.yellowAccent
                                        : Color.white.opacity(0.16)
                                )
                                .frame(height: 4)
                                .animation(.spring(response: 0.35, dampingFraction: 0.7), value: currentStepIndex)
                        }
                    }
                    .frame(maxWidth: 160)
                    
                    Text(steps[currentStepIndex].title)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.78))
                        .contentTransition(.numericText())
                }
                .opacity(isVisible ? 1.0 : 0.0)
                .padding(.horizontal, 32)
                .padding(.bottom, 54)
            }
        }
        .task {
            await startSequence()
        }
    }
    
    // MARK: - Sequência Automatizada
    
    @MainActor
    private func startSequence() async {
        ambientGlow = true
        
        // Entrada visual fluida
        withAnimation(.spring(response: 0.7, dampingFraction: 0.75)) {
            isVisible = true
            cardTiltY = 0.0
        }
        
        if !reduceMotion {
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true).delay(0.6)) {
                cardFloatOffset = -8
            }
        }
        
        // Execução das etapas de inicialização
        for index in steps.indices {
            let delayNanos = UInt64(steps[index].duration * 1_000_000_000)
            try? await Task.sleep(nanoseconds: delayNanos)
            guard !Task.isCancelled else { return }
            
            withAnimation(.easeInOut(duration: 0.25)) {
                currentStepIndex = index
            }
        }
        
        // Pequeno respiro antes de passar para a tela principal
        try? await Task.sleep(nanoseconds: 200_000_000)
        guard !Task.isCancelled else { return }
        
        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
            onFinished()
        }
    }
}

// MARK: - Modelo de Etapa

private struct LoadingStep {
    let title: String
    let duration: Double
}

// MARK: - Componente do Cluster de Peões e Dado 3D

private struct PremiumCardEmblem: View {
    var body: some View {
        ZStack {
            PlayfulMedallion(initial: "R", color: .red, size: 58)
                .offset(x: -50, y: 10)
            PlayfulMedallion(initial: "B", color: .blue, size: 58)
                .offset(x: 50, y: 10)
            
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(PlayfulPalette.gold)
                Image(systemName: "dice.fill")
                    .font(.system(size: 30, weight: .black))
                    .foregroundStyle(PlayfulPalette.inkDeep)
            }
            .frame(width: 72, height: 72)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white, lineWidth: 3)
            )
            .playful3DSurface(.white, cornerRadius: 18, depth: 6)
        }
        .frame(height: 110)
    }
}

#Preview {
    SplashScreenView(onFinished: {})
}
