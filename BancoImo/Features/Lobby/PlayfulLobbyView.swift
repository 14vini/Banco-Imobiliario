//
//  PlayfulLobbyView.swift
//  BancoImo
//
//  Created by Kaua on 27/12/26.
//

import SwiftUI

/// Lobby principal do redesign Stitch: pôster 3D, busca de PIN, dois modos numerados e dock de pílulas flutuantes.
struct PlayfulLobbyView: View {
    @Bindable var viewModel: GameViewModel
    let onStartSetup: () -> Void
    let onEnterQR: () -> Void
    let onOpenHost: () -> Void

    @State private var pinInput: String = ""
    @State private var toastMessage: String? = nil
    @State private var dismissTask: Task<Void, Never>? = nil

    private var hasResumableGame: Bool {
        viewModel.hasSavedGame && !viewModel.transactions.isEmpty
    }

    var body: some View {
        ZStack(alignment: .top) {
            PlayfulStage.lobby.gradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header.playfulEnter(delay: 0)
                Spacer(minLength: 8)
                stage.playfulEnter(delay: 0.07)
                Spacer(minLength: 8)
                dock.playfulEnter(delay: 0.14)
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 18)
            .frame(maxWidth: 440)

            if let toastMessage {
                PlayfulToastPill(message: toastMessage)
                    .padding(.top, 70)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(10)
            }
        }
        .onDisappear { dismissTask?.cancel() }
    }

    // MARK: - Cabeçalho

    private var header: some View {
        HStack {
            ZStack {
                Circle().fill(PlayfulPalette.darkSurface)
                Image(systemName: "dollarsign.circle.fill")
                    .font(.system(size: 24, weight: .black))
                    .foregroundStyle(PlayfulPalette.yellowAccent)
            }
            .frame(width: 44, height: 44)
            .overlay(Circle().stroke(Color.white, lineWidth: 3))
            .playful3DSurface(.white, cornerRadius: 22, depth: 5)

            Spacer()

            PlayfulCircleButton(
                systemImage: viewModel.isSoundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill",
                accessibilityLabel: "Alternar som"
            ) {
                viewModel.isSoundEnabled.toggle()
            }

            ZStack(alignment: .topLeading) {
                PlayfulCircleButton(
                    systemImage: "bell.fill",
                    accessibilityLabel: "Partida em andamento"
                ) {
                    showToast(hasResumableGame ? "Partida salva pronta para continuar" : "Nenhuma partida em andamento")
                }
                if hasResumableGame {
                    Text("1")
                        .font(.system(size: 10, weight: .black, design: .monospaced))
                        .foregroundStyle(PlayfulPalette.yellowAccent)
                        .frame(width: 18, height: 18)
                        .background(PlayfulPalette.darkSurface)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                        .offset(x: -4, y: -4)
                }
            }
        }
    }

    // MARK: - Palco Central

    private var stage: some View {
        VStack(spacing: 18) {
            VStack(spacing: -26) {
                PlayfulPosterTitle(text: "BANCOIMO!", size: 58)
                playfulMascotCluster
            }

            VStack(spacing: 12) {
                Text("Escolha sua partida local")
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .foregroundStyle(PlayfulPalette.ink)
                    .multilineTextAlignment(.center)

                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(PlayfulPalette.slateText)

                    TextField("PIN da mesa (ex: 77B9)", text: $pinInput)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .foregroundStyle(PlayfulPalette.ink)
                        .accessibilityLabel("Código da mesa ou amigo")

                    Button {
                        let pin = pinInput.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
                        if !pin.isEmpty {
                            MultipeerGameService.shared.startClient(targetSessionId: pin)
                            showToast("Procurando mesa #\(pin) na rede local")
                        } else if hasResumableGame {
                            viewModel.resumeGame()
                        } else {
                            showToast("Nenhuma partida salva para continuar")
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Circle().fill(PlayfulPalette.limeAccent).frame(width: 7, height: 7)
                            Text("Continuar")
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(Playful3DButtonStyle(kind: .emerald, cornerRadius: 999, depth: 3))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .playful3DSurface(.white, cornerRadius: 999, depth: 4)
            }

            HStack(alignment: .top, spacing: 16) {
                modeTile(
                    number: "1",
                    icon: "square.grid.2x2.fill",
                    title: "Criar Mesa",
                    subtitle: "Passo a passo em 3 etapas",
                    tint: .blue,
                    action: onStartSetup
                )
                modeTile(
                    number: "2",
                    icon: "qrcode.viewfinder",
                    title: "Entrar QR",
                    subtitle: "Celular como carteira",
                    tint: .purple,
                    action: onEnterQR
                )
            }
        }
    }

    private var playfulMascotCluster: some View {
        ZStack {
            PlayfulMedallion(initial: "R", color: .red, size: 62)
                .offset(x: -52, y: 12)
            PlayfulMedallion(initial: "B", color: .blue, size: 62)
                .offset(x: 52, y: 12)
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(PlayfulPalette.gold)
                Image(systemName: "dice.fill")
                    .font(.system(size: 34, weight: .black))
                    .foregroundStyle(PlayfulPalette.inkDeep)
            }
            .frame(width: 76, height: 76)
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white, lineWidth: 3))
            .playful3DSurface(.white, cornerRadius: 18, depth: 6)
        }
        .frame(height: 118)
        .playfulFloat3D()
    }

    private func modeTile(
        number: String,
        icon: String,
        title: String,
        subtitle: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            SoundManager.play(.buttonTap)
            HapticManager.impact(.medium)
            action()
        } label: {
            VStack(spacing: 8) {
                ZStack(alignment: .leading) {
                    Text(number)
                        .font(.system(size: 62, weight: .black, design: .rounded))
                        .foregroundStyle(tint)
                        .shadow(
                            color: PlayfulPalette.adaptive(
                                light: Color.white.opacity(0.9),
                                dark: PlayfulPalette.inkDeep.opacity(0.75)
                            ),
                            radius: 0, x: 0, y: 3
                        )
                        .offset(x: -6)
                    ZStack {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(tint.gradient)
                        Image(systemName: icon)
                            .font(.system(size: 26, weight: .black))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 76, height: 76)
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white, lineWidth: 4))
                    .playful3DSurface(.white, cornerRadius: 18, depth: 5)
                    .offset(x: 46)
                }
                .frame(height: 84)

                Text(title)
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundStyle(PlayfulPalette.ink)
                Text(subtitle)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(PlayfulPalette.slateText)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(number): \(title). \(subtitle)")
    }

    // MARK: - Dock Flutuante

    private var dock: some View {
        HStack(spacing: 12) {
            HStack(spacing: 6) {
                dockButton(icon: "house.fill", label: "Início", isActive: true) {
                    showToast("Você já está no início")
                }
                dockButton(icon: "qrcode.viewfinder", label: "Escanear QR") {
                    onEnterQR()
                }
            }
            .padding(6)
            .playful3DSurface(.white, cornerRadius: 999, depth: 4)

            Button {
                SoundManager.play(.buttonTap)
                HapticManager.impact(.medium)
                onOpenHost()
            } label: {
                Image(systemName: "square.grid.2x2.fill")
                    .font(.system(size: 20, weight: .black))
                    .foregroundStyle(PlayfulPalette.yellowAccent)
                    .frame(width: 54, height: 54)
            }
            .buttonStyle(Playful3DButtonStyle(kind: .dark, cornerRadius: 27, depth: 4))
            .accessibilityLabel("Abrir QR Code da mesa")

            HStack(spacing: 6) {
                dockButton(icon: "person.2.fill", label: "Criar mesa") {
                    onStartSetup()
                }
                dockButton(icon: "trophy.fill", label: "Ranking") {
                    if let leader = viewModel.richestPlayer {
                        showToast("1º lugar: \(leader.name) • \(leader.balance.asCurrency)")
                    } else {
                        showToast("Nenhum jogador na mesa ainda")
                    }
                }
            }
            .padding(6)
            .playful3DSurface(.white, cornerRadius: 999, depth: 4)
        }
    }

    private func dockButton(
        icon: String,
        label: String,
        isActive: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            SoundManager.play(.buttonTap)
            HapticManager.impact(.light)
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(isActive ? PlayfulPalette.inkDeep : PlayfulPalette.ink)
                .frame(width: 38, height: 38)
                .background(isActive ? PlayfulPalette.yellowAccent : PlayfulPalette.surface)
                .clipShape(Circle())
                .overlay(
                    Circle().stroke(isActive ? PlayfulPalette.ink : PlayfulPalette.slateBorder, lineWidth: isActive ? 2 : 1)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func showToast(_ message: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            toastMessage = message
        }
        dismissTask?.cancel()
        dismissTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_400_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.2)) {
                toastMessage = nil
            }
        }
    }
}

#Preview {
    let vm = GameViewModel()
    vm.players = [
        Player(name: "Lucas", balance: 2000, color: .red),
        Player(name: "Mariana", balance: 2000, color: .blue)
    ]
    return PlayfulLobbyView(
        viewModel: vm,
        onStartSetup: {},
        onEnterQR: {},
        onOpenHost: {}
    )
}
