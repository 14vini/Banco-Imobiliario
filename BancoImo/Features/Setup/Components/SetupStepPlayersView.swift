//
//  SetupStepPlayersView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Passo 2 do onboarding: cadastro de amigos, escolha de peões e lista de jogadores em pílulas 3D.
struct SetupStepPlayersView: View {
    @Bindable var viewModel: GameViewModel
    let onNext: () -> Void

    @State private var newPlayerName: String = ""
    @State private var selectedColor: PlayerColor = .blue
    @FocusState private var isNameFieldFocused: Bool

    private var canProceed: Bool {
        viewModel.players.count >= viewModel.minPlayers
    }

    var body: some View {
        ZStack {
            PlayfulStage.players.gradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 8)
                header.playfulEnter(delay: 0)
                Spacer(minLength: 10)
                stepContent.playfulEnter(delay: 0.07)
                Spacer(minLength: 8)
                PlayfulPrimaryCTA(
                    title: canProceed ? "Avançar: Ajustes da Mesa" : "Adicione pelo menos 2 jogadores",
                    isEnabled: canProceed,
                    action: onNext
                )
                .playfulEnter(delay: 0.14)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 18)
            .frame(maxWidth: 440)
        }
        .onAppear {
            selectedColor = viewModel.nextSuggestedColor
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            PlayfulPosterTitle(text: "MONTE A MESA", size: 42)
            Text(canProceed
                 ? "\(viewModel.players.count) amigos prontos! Adicione até \(viewModel.maxPlayers) jogadores."
                 : "Adicione pelo menos \(viewModel.minPlayers) jogadores para iniciar a mesa.")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(PlayfulPalette.slateText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
        }
    }

    private var stepContent: some View {
        VStack(spacing: 18) {
            // Campo de adicionar amigo em pílula 3D
            HStack(spacing: 10) {
                TextField("Nome do amigo (ex: Mariana)", text: $newPlayerName)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(PlayfulPalette.ink)
                    .focused($isNameFieldFocused)
                    .onSubmit { submitPlayer() }
                    .padding(.leading, 12)
                    .accessibilityLabel("Nome do amigo")

                Button {
                    submitPlayer()
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 17, weight: .black))
                        .foregroundStyle(PlayfulPalette.limeAccent)
                        .frame(width: 40, height: 40)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .dark, cornerRadius: 20, depth: 3))
                .disabled(!canAddPlayer)
                .accessibilityLabel("Adicionar jogador")
            }
            .padding(6)
            .playful3DSurface(.white, cornerRadius: 999, depth: 4)

            // Gamas de cores do peão
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(PlayerColor.allCases) { color in
                        ColorChip(
                            color: color,
                            isSelected: selectedColor == color,
                            isUsedByAnotherPlayer: viewModel.players.contains { $0.color == color }
                        ) {
                            selectedColor = color
                        }
                    }
                }
                .padding(.horizontal, 4)
                .padding(.vertical, 4)
            }

            VStack(spacing: 10) {
                HStack {
                    Text("Amigos na mesa")
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundStyle(PlayfulPalette.ink)
                    Spacer()
                    Text("\(viewModel.players.count) / \(viewModel.maxPlayers)")
                        .font(.system(size: 12, weight: .heavy, design: .monospaced))
                        .foregroundStyle(PlayfulPalette.cobaltText)
                }

                if viewModel.players.isEmpty {
                    Text("Digite um nome acima para adicionar")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(PlayfulPalette.slateText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 22)
                        .playful3DSurface(.white, cornerRadius: 20, depth: 3)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 9) {
                            ForEach(viewModel.players) { player in
                                PlayerSetupCard(
                                    player: player,
                                    isHost: viewModel.hostPlayerId == player.id,
                                    onSetHost: {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                            viewModel.setHostPlayer(id: player.id)
                                        }
                                    },
                                    onDelete: {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                            viewModel.removePlayer(id: player.id)
                                            selectedColor = viewModel.nextSuggestedColor
                                        }
                                    }
                                )
                                .transition(.asymmetric(
                                    insertion: .scale(scale: 0.9).combined(with: .opacity),
                                    removal: .opacity.combined(with: .move(edge: .trailing))
                                ))
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    .frame(maxHeight: 260)
                }
            }
        }
    }

    private var canAddPlayer: Bool {
        !newPlayerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        viewModel.players.count < viewModel.maxPlayers
    }

    private func submitPlayer() {
        if viewModel.addPlayer(name: newPlayerName, color: selectedColor) {
            newPlayerName = ""
            selectedColor = viewModel.nextSuggestedColor
            isNameFieldFocused = false
            SoundManager.play(.coinDrop)
            HapticManager.impact(.medium)
        }
    }
}

#Preview {
    let vm = GameViewModel()
    vm.updateInitialBalance(2000)
    vm.addPlayer(name: "Lucas", color: .red)
    vm.addPlayer(name: "Mariana", color: .blue)
    return SetupStepPlayersView(viewModel: vm, onNext: {})
}
