//
//  SetupView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Tela inicial (Home Hub) e Onboarding Wizard Passo a Passo para criação e início de partidas com animações fluidas 3D.
struct SetupView: View {
    @Bindable var viewModel: GameViewModel
    
    // Estado de exibição do Wizard (false = Home Hub, true = Passo a Passo)
    @State private var isWizardActive: Bool = false
    @State private var currentStep: Int = 1 // 1: Saldo, 2: Jogadores, 3: Mesa Pronta
    @State private var isNavigatingForward: Bool = true
    
    @State private var showConfirmReset: Bool = false
    @State private var showQRScanner: Bool = false
    @State private var showMultiplayerHostModal: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack{
                // Fundo do Lobby Stitch
                PlayfulStage.lobby.gradient
                    .ignoresSafeArea()
                
                if !isWizardActive {
                    // MARK: - 1. Home Hub (Tela Inicial Limpa)
                    homeHubView
                        .transition(
                            .asymmetric(
                                insertion: .opacity.combined(with: .scale(scale: 0.96)),
                                removal: .opacity.combined(with: .scale(scale: 0.96))
                            )
                        )
                } else {
                    // MARK: - 2. Wizard de Criação em 3 Passos
                    wizardContainerView
                        .transition(
                            .asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            )
                        )
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isWizardActive)
            .animation(.spring(response: 0.35, dampingFraction: 0.75), value: currentStep)
            .navigationBarHidden(true)
            .confirmationDialog(
                "Apagar Dados da Mesa?",
                isPresented: $showConfirmReset,
                titleVisibility: .visible
            ) {
                Button("Apagar Dados e Começar do Zero", role: .destructive) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        viewModel.resetGame()
                        currentStep = 1
                        isWizardActive = false
                    }
                }
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Esta ação apagará os jogadores cadastrados e os saldos da mesa.")
            }
            .alert(
                "Atenção",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.errorMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .sheet(isPresented: $showQRScanner) {
                QRCodeScannerView(
                    onScannedQR: { _ in
                        showQRScanner = false
                    },
                    onCancel: {
                        showQRScanner = false
                    }
                )
            }
            .sheet(isPresented: $showMultiplayerHostModal) {
                MultiplayerHostModalView(viewModel: viewModel)
            }
        }
    }
    
    // MARK: - 1. Lobby Playful (Redesign Stitch)

    private var homeHubView: some View {
        PlayfulLobbyView(
            viewModel: viewModel,
            onStartSetup: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    currentStep = 1
                    isWizardActive = true
                }
            },
            onEnterQR: {
                showQRScanner = true
            },
            onOpenHost: {
                showMultiplayerHostModal = true
            },
            onReset: {
                showConfirmReset = true
            }
        )
        .transition(
            .asymmetric(
                insertion: .opacity.combined(with: .scale(scale: 0.96)),
                removal: .opacity.combined(with: .scale(scale: 0.96))
            )
        )
    }

    // MARK: - 2. Wizard Container View (Gradiente do Passo + Cabeçalho 3D)

    private var currentStage: PlayfulStage {
        switch currentStep {
        case 1: return .initialBalance
        case 2: return .players
        default: return .ready
        }
    }

    private var wizardContainerView: some View {
        ZStack {
            currentStage.gradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                wizardTopBar
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                    .padding(.bottom, 4)
                    .frame(maxWidth: 440)

                ZStack {
                    switch currentStep {
                    case 1:
                        SetupStepInitialBalanceView(viewModel: viewModel) {
                            goToStep(2)
                        }
                        .transition(stepTransition)

                    case 2:
                        SetupStepPlayersView(viewModel: viewModel) {
                            goToStep(3)
                        }
                        .transition(stepTransition)

                    case 3:
                        SetupStepReadyView(viewModel: viewModel) {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                viewModel.startGame()
                            }
                        }
                        .transition(stepTransition)

                    default:
                        EmptyView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: currentStep)
    }

    // MARK: - Cabeçalho do Wizard (Volta / Etapas / Reiniciar)

    private var wizardTopBar: some View {
        HStack(spacing: 10) {
            PlayfulCircleButton(
                systemImage: "arrow.backward",
                accessibilityLabel: currentStep == 1 ? "Voltar ao início" : "Voltar"
            ) {
                if currentStep > 1 {
                    goToStep(currentStep - 1, isForward: false)
                } else {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        isWizardActive = false
                    }
                }
            }

            Spacer(minLength: 4)

            PlayfulStepIndicator(
                currentStep: currentStep,
                titles: ["Saldo", "Amigos", "Iniciar"],
                accent: currentStage.stepAccent
            )

            Spacer(minLength: 4)

            if !viewModel.players.isEmpty {
                PlayfulCircleButton(
                    systemImage: "arrow.counterclockwise",
                    accessibilityLabel: "Reiniciar configuração"
                ) {
                    showConfirmReset = true
                }
            } else {
                Color.clear.frame(width: 40, height: 40)
            }
        }
    }

    // MARK: - Helpers de Navegação e Transição
    
    private func goToStep(_ step: Int, isForward: Bool = true) {
        isNavigatingForward = isForward
        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
            currentStep = step
        }
    }
    
    private var stepTransition: AnyTransition {
        if isNavigatingForward {
            return .asymmetric(
                insertion: .move(edge: .trailing).combined(with: .opacity),
                removal: .move(edge: .leading).combined(with: .opacity)
            )
        } else {
            return .asymmetric(
                insertion: .move(edge: .leading).combined(with: .opacity),
                removal: .move(edge: .trailing).combined(with: .opacity)
            )
        }
    }
}

#Preview {
    SetupView(viewModel: GameViewModel())
}
