//
//  PlayfulMesaView.swift
//  BancoImo
//
//  Created by Kaua on 27/12/26.
//

import SwiftUI

/// Mesa Playful do redesign Stitch para iPhone: pôster do jogador da vez e maquininha 3D com teclado tátil.
struct PlayfulMesaView: View {
    @Bindable var viewModel: GameViewModel
    @State private var multipeerService = MultipeerGameService.shared

    @State private var selectedPlayerId: UUID? = nil
    @State private var targetMode: TargetMode = .bank
    @State private var amountDigits: String = "0"
    @State private var activePlayerForTransaction: Player? = nil
    @State private var showPropertiesSheet = false
    @State private var showTransactionHistory = false
    @State private var showSettingsSheet = false
    @State private var showRankingSheet = false
    @State private var showHostModal = false
    @State private var toastMessage: String? = nil
    @State private var toastTask: Task<Void, Never>? = nil
    @State private var diceRollTrigger: Int = 0
    @State private var floatingDelta: FloatingDelta? = nil

    private enum TargetMode { case bank, friend }

    private struct FloatingDelta: Identifiable {
        let id = UUID()
        let amount: Decimal
        let isPositive: Bool
    }

    private var activePlayer: Player {
        if let id = selectedPlayerId, let found = viewModel.players.first(where: { $0.id == id }) {
            return found
        }
        return viewModel.players.first ?? Player(name: "Jogador", balance: 1500, color: .blue)
    }

    private var rankedPlayers: [Player] {
        viewModel.players.sorted { p1, p2 in
            if p1.isBankrupt != p2.isBankrupt { return !p1.isBankrupt }
            return p1.balance > p2.balance
        }
    }

    private var rankOfActivePlayer: Int {
        rankedPlayers.firstIndex(where: { $0.id == activePlayer.id }).map { $0 + 1 } ?? 1
    }

    /// Próximo jogador da mesa (destino do "Passar vez" e do modo amigo).
    private var nextPlayer: Player? {
        let players = viewModel.players
        guard players.count > 1 else { return nil }
        let currentIndex = players.firstIndex(where: { $0.id == activePlayer.id }) ?? 0
        return players[(currentIndex + 1) % players.count]
    }

    private var enteredAmount: Decimal {
        Decimal(string: amountDigits) ?? 0
    }

    private var receiveLabel: String {
        if targetMode == .friend, let other = nextPlayer {
            return "Cobrar \(other.name)"
        }
        return "Receber do Banco"
    }

    private var payLabel: String {
        if targetMode == .friend, let other = nextPlayer {
            return "Pagar \(other.name)"
        }
        return "Pagar ao Banco"
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                PlayfulStage.mesa.gradient
                    .ignoresSafeArea()

                GeometryReader { geo in
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 0) {
                            header.playfulEnter(delay: 0)
                            Spacer(minLength: 8)
                            playerHero.playfulEnter(delay: 0.06)
                            Spacer(minLength: 10)
                            maquininha.playfulEnter(delay: 0.12)
                            Spacer(minLength: 8)
                            dock.playfulEnter(delay: 0.18)
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 12)
                        .padding(.bottom, 14)
                        .frame(maxWidth: 440, minHeight: geo.size.height)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                }

                if let notif = viewModel.remoteActionNotification {
                    PlayfulToastPill(message: "\(notif.title) • \(notif.subtitle)")
                        .padding(.horizontal, 20)
                        .padding(.top, 64)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .zIndex(20)
                } else if let undoMsg = viewModel.undoToastMessage {
                    UndoToastView(message: undoMsg) {
                        viewModel.undoToastMessage = nil
                    }
                    .padding(.top, 64)
                    .zIndex(15)
                } else if let toastMessage {
                    PlayfulToastPill(message: toastMessage)
                        .padding(.top, 64)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .zIndex(10)
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                if selectedPlayerId == nil {
                    selectedPlayerId = viewModel.players.first?.id
                }
            }
            .onDisappear { toastTask?.cancel() }
            .confirmationDialog(
                "Encerrar Partida",
                isPresented: $viewModel.showResetConfirmation,
                titleVisibility: .visible
            ) {
                Button("Encerrar e Apagar Jogo", role: .destructive) {
                    viewModel.resetGame()
                }
                Button("Continuar Jogando", role: .cancel) {}
            } message: {
                Text("Deseja realmente apagar a partida e todo o extrato da mesa?")
            }
            .alert(
                "Atenção",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.errorMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .sheet(item: $activePlayerForTransaction) { player in
                TransactionModalView(
                    viewModel: viewModel,
                    player: player,
                    initialTab: targetMode == .friend ? 1 : 0,
                    initialAmount: enteredAmount
                )
            }
            .sheet(isPresented: $showPropertiesSheet) {
                PropertyCatalogView(viewModel: viewModel)
            }
            .sheet(isPresented: $showTransactionHistory) {
                TransactionHistoryView(viewModel: viewModel)
            }
            .sheet(isPresented: $showSettingsSheet) {
                mesaSettingsSheet
            }
            .sheet(isPresented: $showRankingSheet) {
                rankingSheet
            }
            .sheet(isPresented: $showHostModal) {
                MultiplayerHostModalView(viewModel: viewModel)
            }
        }
    }

    // MARK: - Cabeçalho

    private var header: some View {
        HStack(spacing: 8) {
            PlayfulCircleButton(systemImage: "pause.fill", accessibilityLabel: "Pausar partida") {
                viewModel.pauseGame()
            }

            Button {
                showHostModal = true
            } label: {
                Text("\(viewModel.formattedElapsedTime) • #\(multipeerService.currentSessionId)")
                    .font(.system(size: 11, weight: .heavy, design: .monospaced))
                    .foregroundStyle(PlayfulPalette.ink)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
            }
            .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 999, depth: 3))
            .accessibilityLabel("Abrir PIN da mesa")

            Spacer(minLength: 0)

            PlayfulCircleButton(
                systemImage: "arrow.uturn.backward",
                accessibilityLabel: "Desfazer última jogada",
                isEnabled: viewModel.canUndo
            ) {
                viewModel.undoLastTransaction()
            }

            PlayfulCircleButton(
                systemImage: viewModel.isSoundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill",
                accessibilityLabel: "Alternar som"
            ) {
                viewModel.isSoundEnabled.toggle()
            }
        }
    }

    // MARK: - Jogador da Vez

    private var playerHero: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                Text("SUA VEZ")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundStyle(PlayfulPalette.yellowAccent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(PlayfulPalette.darkSurface)
                    .clipShape(Capsule())
                    .playful3DSurface(.dark, cornerRadius: 999, depth: 3)

                HStack(spacing: 4) {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 11))
                    Text("\(rankOfActivePlayer)º Lugar")
                        .font(.system(size: 11, weight: .black, design: .rounded))
                }
                .foregroundStyle(PlayfulPalette.ink)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .playful3DSurface(.white, cornerRadius: 999, depth: 3)
            }

            PlayfulPosterTitle(text: activePlayer.name, size: 42)

            HStack(alignment: .top, spacing: 6) {
                statColumn(
                    icon: "banknote.fill",
                    value: activePlayer.balance.asCurrency,
                    caption: "Saldo",
                    valueColor: PlayfulPalette.ink,
                    delta: floatingDelta
                )

                VStack(spacing: 6) {
                    ZStack(alignment: .topTrailing) {
                        PlayfulMedallion(
                            initial: String(activePlayer.name.prefix(1)).uppercased(),
                            color: activePlayer.color.color,
                            size: 72
                        )
                        .playfulFloat3D()
                        Image(systemName: "star.fill")
                            .font(.system(size: 11, weight: .black))
                            .foregroundStyle(PlayfulPalette.inkDeep)
                            .frame(width: 24, height: 24)
                            .background(PlayfulPalette.gold)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white, lineWidth: 2))
                            .offset(x: 6, y: -4)
                    }
                    .contextMenu {
                        Button {
                            viewModel.receiveSalary(for: activePlayer.id)
                        } label: {
                            Label("Receber salário +2.000", systemImage: "plus.circle.fill")
                        }
                        Button {
                            activePlayerForTransaction = activePlayer
                        } label: {
                            Label("Abrir calculadora do caixa", systemImage: "dollarsign.circle.fill")
                        }
                        Divider()
                        if activePlayer.isBankrupt {
                            Button {
                                viewModel.toggleBankruptcy(for: activePlayer.id)
                            } label: {
                                Label("Cancelar falência", systemImage: "checkmark.circle.fill")
                            }
                        } else {
                            Button(role: .destructive) {
                                viewModel.toggleBankruptcy(for: activePlayer.id)
                            } label: {
                                Label("Declarar falência", systemImage: "xmark.octagon.fill")
                            }
                        }
                    }
                    Ellipse()
                        .fill(PlayfulPalette.cobaltText)
                        .frame(width: 54, height: 8)
                        .playfulShadowPulse()
                }
                .frame(maxWidth: .infinity)

                statColumn(
                    icon: "house.fill",
                    value: "\(viewModel.properties(for: activePlayer.id).count) posses",
                    caption: "Imóveis",
                    valueColor: PlayfulPalette.cobaltText
                )
            }

            // Controle único de passagem de vez (Stitch: "Passar vez → <próximo>")
            if let nextPlayer {
                Button {
                    passTurn()
                } label: {
                    HStack(spacing: 6) {
                        Text("Passar vez")
                        Image(systemName: "arrow.forward")
                            .font(.system(size: 12, weight: .black))
                        Text(nextPlayer.name)
                            .fontWeight(.heavy)
                    }
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(PlayfulPalette.inkDeep)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 7)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .gold, depth: 3))
                .accessibilityLabel("Passar vez para \(nextPlayer.name)")
            }
        }
    }

    private func statColumn(
        icon: String,
        value: String,
        caption: String,
        valueColor: Color,
        delta: FloatingDelta? = nil
    ) -> some View {
        VStack(spacing: 2) {
            ZStack {
                Circle().fill(PlayfulPalette.gold)
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .black))
                    .foregroundStyle(PlayfulPalette.inkDeep)
            }
            .frame(width: 34, height: 34)
            .overlay(Circle().stroke(Color.white, lineWidth: 2))
            .playful3DSurface(.white, cornerRadius: 17, depth: 3)

            Text(value)
                .font(.system(size: 13, weight: .heavy, design: .monospaced))
                .foregroundStyle(valueColor)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .playfulBalancePop(trigger: value)
            Text(caption)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(PlayfulPalette.slateText)
        }
        .frame(maxWidth: .infinity)
        .overlay(alignment: .top) {
            if let delta {
                PlayfulDeltaBadge(amount: delta.amount, isPositive: delta.isPositive) {
                    withAnimation { floatingDelta = nil }
                }
                .offset(y: -18)
            }
        }
    }

    // MARK: - Maquininha BancoImo Pay

    private var maquininha: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                HStack(spacing: 5) {
                    Button {
                        withAnimation(.spring(response: 0.2, dampingFraction: 0.8)) {
                            targetMode = .bank
                        }
                        HapticManager.selection()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "building.columns.fill")
                                .font(.system(size: 12, weight: .black))
                                .foregroundStyle(targetMode == .bank ? PlayfulPalette.yellowAccent : PlayfulPalette.ink)
                            Text("Banco")
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                                .foregroundStyle(targetMode == .bank ? .white : PlayfulPalette.ink)
                        }
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                    }
                    .buttonStyle(Playful3DButtonStyle(
                        kind: targetMode == .bank ? .dark : .white,
                        cornerRadius: 999,
                        depth: 2.5
                    ))
                    .accessibilityLabel("Negociar com o Banco")

                    if let nextPlayer {
                        Button {
                            withAnimation(.spring(response: 0.2, dampingFraction: 0.8)) {
                                targetMode = .friend
                            }
                            HapticManager.selection()
                        } label: {
                            HStack(spacing: 5) {
                                Circle()
                                    .fill(nextPlayer.color.color)
                                    .frame(width: 18, height: 18)
                                    .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                                Text(nextPlayer.name)
                                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                            }
                            .foregroundStyle(targetMode == .friend ? .white : PlayfulPalette.ink)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                        }
                        .buttonStyle(Playful3DButtonStyle(
                            kind: targetMode == .friend ? .dark : .white,
                            cornerRadius: 999,
                            depth: 2.5
                        ))
                        .accessibilityLabel("Negociar com \(nextPlayer.name)")
                    }
                }

                Spacer(minLength: 0)

                Text("R$ \(formatDigits(amountDigits))")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(PlayfulPalette.ink)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .shadow(
                        color: PlayfulPalette.adaptive(
                            light: Color.white.opacity(0.9),
                            dark: PlayfulPalette.inkDeep.opacity(0.75)
                        ),
                        radius: 0, x: 0, y: 2
                    )

                PlayfulCircleButton(
                    systemImage: "delete.left",
                    accessibilityLabel: "Limpar valor",
                    size: 34
                ) {
                    amountDigits = "0"
                }
            }

            HStack(spacing: 8) {
                ForEach([2000, 1000, 500], id: \.self) { quick in
                    Button {
                        appendAmount(quick)
                    } label: {
                        Text("+\(quick)")
                            .font(.system(size: 12, weight: .heavy, design: .monospaced))
                            .foregroundStyle(quick == 2000 ? PlayfulPalette.cobaltText : PlayfulPalette.ink)
                            .frame(maxWidth: .infinity)
                            .frame(height: 32)
                    }
                    .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 16, depth: 3))
                }

                Button {
                    if !viewModel.isDiceEnabled { viewModel.isDiceEnabled = true }
                    diceRollTrigger += 1
                    viewModel.rollDice()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "dice.fill")
                            .font(.system(size: 13, weight: .black))
                            .playfulDiceTumble(trigger: diceRollTrigger)
                        Text("Dados")
                            .font(.system(size: 12, weight: .black, design: .rounded))
                    }
                    .foregroundStyle(PlayfulPalette.inkDeep)
                    .frame(maxWidth: .infinity)
                    .frame(height: 32)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .yellow, cornerRadius: 16, depth: 3))
            }

            let keys: [[String]] = [
                ["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], ["00", "0", "000"]
            ]
            ForEach(keys, id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(row, id: \.self) { key in
                        Button {
                            appendDigits(key)
                        } label: {
                            Text(key)
                                .font(.system(size: 19, weight: .heavy, design: .monospaced))
                                .foregroundStyle(PlayfulPalette.ink)
                                .frame(maxWidth: .infinity)
                                .frame(height: 38)
                        }
                        .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 14, depth: 3))
                        .accessibilityLabel("Tecla \(key)")
                    }
                }
            }

            HStack(spacing: 10) {
                Button {
                    guard enteredAmount > 0 else { return showToast("Digite um valor para receber") }
                    let amount = enteredAmount
                    if targetMode == .friend, let other = nextPlayer {
                        guard viewModel.transferMoney(from: other.id, to: activePlayer.id, amount: amount) else {
                            return showToast("Não foi possível cobrar \(other.name)")
                        }
                    } else {
                        viewModel.adjustBalance(for: activePlayer.id, delta: amount)
                    }
                    floatingDelta = FloatingDelta(amount: amount, isPositive: true)
                    amountDigits = "0"
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.down.left")
                        Text(receiveLabel)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .padding(.horizontal, 8)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .emerald, cornerRadius: 22, depth: 4))
                .accessibilityLabel(receiveLabel)

                Button {
                    guard enteredAmount > 0 else { return showToast("Digite um valor para pagar") }
                    let amount = enteredAmount
                    if targetMode == .friend, let other = nextPlayer {
                        guard viewModel.transferMoney(from: activePlayer.id, to: other.id, amount: amount) else {
                            return showToast("Não foi possível pagar \(other.name)")
                        }
                    } else {
                        viewModel.adjustBalance(for: activePlayer.id, delta: -amount)
                    }
                    floatingDelta = FloatingDelta(amount: amount, isPositive: false)
                    amountDigits = "0"
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.up.right")
                        Text(payLabel)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .padding(.horizontal, 8)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .crimson, cornerRadius: 22, depth: 4))
                .accessibilityLabel(payLabel)
            }
        }
    }

    // MARK: - Dock Flutuante

    private var dock: some View {
        HStack(spacing: 10) {
            HStack(spacing: 4) {
                dockButton(icon: "house.fill", label: "Voltar ao início") { viewModel.pauseGame() }
                dockButton(icon: "building.2.fill", label: "Imóveis") { showPropertiesSheet = true }
            }
            .padding(5)
            .playful3DSurface(.white, cornerRadius: 999, depth: 3)

            Button {
                SoundManager.play(.buttonTap)
                HapticManager.impact(.medium)
                showSettingsSheet = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 18, weight: .black))
                    .foregroundStyle(PlayfulPalette.yellowAccent)
                    .frame(width: 46, height: 46)
            }
            .buttonStyle(Playful3DButtonStyle(kind: .dark, cornerRadius: 23, depth: 3.5))
            .accessibilityLabel("Configurações da mesa")

            HStack(spacing: 4) {
                dockButton(icon: "receipt.fill", label: "Extrato") { showTransactionHistory = true }
                dockButton(icon: "trophy.fill", label: "Ranking") { showRankingSheet = true }
            }
            .padding(5)
            .playful3DSurface(.white, cornerRadius: 999, depth: 3)
        }
    }

    private func dockButton(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button {
            SoundManager.play(.buttonTap)
            HapticManager.impact(.light)
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(PlayfulPalette.ink)
                .frame(width: 36, height: 36)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    // MARK: - Ações e Sheets

    private func appendDigits(_ digits: String) {
        let candidate = (amountDigits == "0" ? "" : amountDigits) + digits
        let trimmed = String(candidate.prefix(7))
        amountDigits = trimmed.isEmpty ? "0" : trimmed
        SoundManager.play(.keypadTap)
    }

    private func appendAmount(_ value: Int) {
        let current = Decimal(string: amountDigits) ?? 0
        let next = min(current + Decimal(value), 9_999_999)
        amountDigits = "\(NSDecimalNumber(decimal: next).intValue)"
        SoundManager.play(.keypadTap)
    }

    private func formatDigits(_ digits: String) -> String {
        let value = Int(digits) ?? 0
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = "."
        return formatter.string(from: NSNumber(value: value)) ?? digits
    }

    private func passTurn() {
        let players = viewModel.players
        guard !players.isEmpty else { return }
        let currentIndex = players.firstIndex(where: { $0.id == activePlayer.id }) ?? 0
        let next = players[(currentIndex + 1) % players.count]
        withAnimation(PlayfulMotion.entrance) {
            selectedPlayerId = next.id
        }
        HapticManager.selection()
        SoundManager.play(.buttonTap)
        showToast("Vez de \(next.name)")
    }

    private func showToast(_ message: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            toastMessage = message
        }
        toastTask?.cancel()
        toastTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            guard !Task.isCancelled, toastMessage == message else { return }
            withAnimation(.easeOut(duration: 0.2)) {
                toastMessage = nil
            }
        }
    }

    private var mesaSettingsSheet: some View {
        NavigationStack {
            ZStack {
                PlayfulStage.mesa.gradient.ignoresSafeArea()
                List {
                    Section("Recursos da Mesa") {
                        Toggle("Dados Virtuais", isOn: $viewModel.isDiceEnabled)
                        Toggle("Efeitos Sonoros", isOn: $viewModel.isSoundEnabled)
                        Toggle("Manter Tela Ativa", isOn: $viewModel.isKeepScreenAwakeEnabled)
                    }
                    Section("Partida") {
                        HStack {
                            Text("Tempo decorrido")
                            Spacer()
                            Text(viewModel.formattedElapsedTime).font(.headline.monospacedDigit())
                        }
                        if viewModel.canUndo {
                            Button("Desfazer última jogada") {
                                showSettingsSheet = false
                                viewModel.undoLastTransaction()
                            }
                        }
                        Button("Encerrar e Apagar Partida", role: .destructive) {
                            showSettingsSheet = false
                            viewModel.showResetConfirmation = true
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Configurações da Mesa")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fechar") { showSettingsSheet = false }
                }
            }
        }
        .presentationDetents([.medium])
    }

    private var rankingSheet: some View {
        NavigationStack {
            ZStack {
                PlayfulStage.mesa.gradient.ignoresSafeArea()
                List {
                    ForEach(Array(rankedPlayers.enumerated()), id: \.element.id) { index, player in
                        HStack(spacing: 12) {
                            Text("\(index + 1)º")
                                .font(.system(size: 13, weight: .black, design: .monospaced))
                                .foregroundStyle(PlayfulPalette.cobaltText)
                            PlayfulMedallion(
                                initial: String(player.name.prefix(1)).uppercased(),
                                color: player.color.color,
                                size: 32
                            )
                            Text(player.name)
                                .font(.system(size: 14, weight: .heavy, design: .rounded))
                            Spacer()
                            Text(player.balance.asCurrency)
                                .font(.system(size: 14, weight: .bold, design: .monospaced))
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Ranking da Mesa")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fechar") { showRankingSheet = false }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    let vm = GameViewModel()
    vm.updateInitialBalance(2000)
    vm.addPlayer(name: "Lucas", color: .red)
    vm.addPlayer(name: "Mariana", color: .blue)
    vm.isGameActive = true
    return PlayfulMesaView(viewModel: vm)
}
