//
//  SetupStepReadyView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Passo 3 do onboarding: resumo da mesa pronta, economia total e recursos antes de iniciar a partida.
struct SetupStepReadyView: View {
    @Bindable var viewModel: GameViewModel
    let onStart: () -> Void

    private var positiveInk: Color {
        PlayfulPalette.adaptive(light: PlayfulPalette.emerald, dark: PlayfulPalette.limeAccent)
    }

    var body: some View {
        ZStack {
            PlayfulStage.ready.gradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 8)
                header.playfulEnter(delay: 0)
                Spacer(minLength: 12)
                stepContent.playfulEnter(delay: 0.07)
                Spacer(minLength: 8)
                PlayfulPrimaryCTA(
                    title: "COMEÇAR PARTIDA",
                    icon: "play.fill",
                    kind: .emerald,
                    titleColor: .white,
                    iconColor: .white,
                    action: {
                        SoundManager.play(.cashRegister)
                        HapticManager.impact(.heavy)
                        onStart()
                    }
                )
                .playfulEnter(delay: 0.14)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 18)
            .frame(maxWidth: 440)
        }
    }

    private var header: some View {
        VStack(spacing: -8) {
            PlayfulPosterTitle(text: "MESA PRONTA!", size: 42)
            ZStack {
                PlayfulMedallion(initial: "R", color: .red, size: 48)
                    .offset(x: -38, y: 10)
                PlayfulMedallion(initial: "B", color: .blue, size: 48)
                    .offset(x: 38, y: 10)
                ZStack {
                    Circle().fill(PlayfulPalette.gold)
                    Image(systemName: "dice.fill")
                        .font(.system(size: 22, weight: .black))
                        .foregroundStyle(PlayfulPalette.inkDeep)
                }
                .frame(width: 54, height: 54)
                .overlay(Circle().stroke(Color.white, lineWidth: 3))
                .playful3DSurface(.white, cornerRadius: 27, depth: 4)
            }
            .frame(height: 76)
            .playfulFloat3D()
        }
    }

    private var stepContent: some View {
        VStack(spacing: 20) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 18) {
                    ForEach(viewModel.players) { player in
                        VStack(spacing: 4) {
                            PlayfulMedallion(
                                initial: String(player.name.prefix(1)).uppercased(),
                                color: player.color.color,
                                size: 48
                            )
                            Text(player.name)
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundStyle(PlayfulPalette.ink)
                                .lineLimit(1)
                            Text(player.balance.asCurrency)
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(positiveInk)
                        }
                    }
                }
                .padding(.horizontal, 4)
            }

            HStack {
                VStack(spacing: 2) {
                    Text("Em circulação")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(PlayfulPalette.slateText)
                    Text(viewModel.totalMoneyInCirculation.asCurrency)
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(PlayfulPalette.ink)
                        .monospacedDigit()
                        .shadow(
                            color: PlayfulPalette.adaptive(
                                light: Color.white.opacity(0.85),
                                dark: PlayfulPalette.inkDeep.opacity(0.75)
                            ),
                            radius: 0, x: 0, y: 2
                        )
                }
                Spacer()
                VStack(spacing: 2) {
                    Text("Por jogador")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(PlayfulPalette.slateText)
                    Text(viewModel.initialBalance.asCurrency)
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(PlayfulPalette.cobaltText)
                        .monospacedDigit()
                }
            }
            .padding(.horizontal, 8)

            VStack(spacing: 10) {
                PlayfulTogglePill(
                    systemImage: "dice.fill",
                    title: "Dados Virtuais 3D",
                    isOn: $viewModel.isDiceEnabled
                )
                PlayfulTogglePill(
                    systemImage: "speaker.wave.2.fill",
                    title: "Efeitos Sonoros (Audio FX)",
                    isOn: $viewModel.isSoundEnabled
                )
            }
        }
    }
}

#Preview {
    let vm = GameViewModel()
    vm.updateInitialBalance(2000)
    vm.addPlayer(name: "Lucas", color: .red)
    vm.addPlayer(name: "Mariana", color: .blue)
    return SetupStepReadyView(viewModel: vm, onStart: {})
}
