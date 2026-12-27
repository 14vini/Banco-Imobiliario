//
//  TransactionModalView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Modal de transações e pagamentos do redesign Stitch: maquininha 3D com visor noturno,
/// fichas táteis, teclado de pílulas extrudadas e ações esmeralda/carmesim adaptativas.
struct TransactionModalView: View {
    let viewModel: GameViewModel
    let player: Player
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedTab: Int // 0: Banco, 1: Pagar a Amigo
    @State private var targetPlayerId: UUID? = nil
    @State private var keypadValueString: String
    @State private var feedbackSuccessMessage: String? = nil

    init(
        viewModel: GameViewModel,
        player: Player,
        initialTab: Int = 0,
        initialAmount: Decimal = 0
    ) {
        self.viewModel = viewModel
        self.player = player
        let amount = initialAmount > 0 ? NSDecimalNumber(decimal: initialAmount).stringValue : ""
        _selectedTab = State(initialValue: initialTab)
        _keypadValueString = State(initialValue: amount)
    }
    
    private var currentPlayer: Player {
        viewModel.players.first(where: { $0.id == player.id }) ?? player
    }
    
    private var otherPlayers: [Player] {
        viewModel.players.filter { $0.id != player.id && !$0.isBankrupt }
    }
    
    private var currentAmount: Decimal {
        Decimal(string: keypadValueString) ?? 0
    }
    
    private var targetPlayer: Player? {
        otherPlayers.first(where: { $0.id == targetPlayerId }) ?? otherPlayers.first
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                PlayfulStage.transactions.gradient
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        PlayfulPosterTitle(text: "CAIXA 3D", size: 34)
                        
                        // MARK: - 1. Header do Jogador
                        currentPlayerCard
                        
                        // MARK: - 2. Seletor de modo em pílulas 3D
                        modeSelector
                        
                        if selectedTab == 1 {
                            // Seletor horizontal de amigos
                            targetPlayerSelector
                        }
                        
                        // MARK: - 3. Visor Noturno do Caixa
                        amountDisplay3DCard
                        
                        // MARK: - 4. Pílulas de Incremento Rápido em 3D Tátil
                        quickPreset3DChips
                        
                        // MARK: - 5. Teclado Numérico 3D (0-9, 00, ⌫)
                        keypad3DGrid
                        
                        // MARK: - 6. Botões de Ação Principal 3D
                        action3DButtonsSection
                            .padding(.top, 4)
                    }
                    .padding(.vertical, 12)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .navigationTitle("Calculadora 3D do Caixa")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Pronto") {
                        HapticManager.impact(.light)
                        SoundManager.play(.buttonTap)
                        dismiss()
                    }
                    .font(.headline.weight(.heavy))
                    .foregroundStyle(PlayfulPalette.ink)
                }
            }
            .onChange(of: selectedTab) { _, _ in
                HapticManager.selection()
                SoundManager.play(.buttonTap)
            }
            .onAppear {
                targetPlayerId = otherPlayers.first?.id
            }
        }
        .presentationDetents([.large])
    }
    
    // MARK: - Subviews de Layout
    
    private var modeSelector: some View {
        HStack(spacing: 8) {
            ForEach([0, 1], id: \.self) { tab in
                Button {
                    selectedTab = tab
                } label: {
                    Text(tab == 0 ? "Banco (+ / -)" : "Pagar a Amigo")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundStyle(selectedTab == tab ? .white : PlayfulPalette.slateText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                }
                .buttonStyle(Playful3DButtonStyle(
                    kind: selectedTab == tab ? .dark : .white,
                    cornerRadius: 999,
                    depth: selectedTab == tab ? 3 : 2.5
                ))
                .accessibilityLabel(tab == 0 ? "Modo Banco" : "Modo Pagar a Amigo")
            }
        }
        .padding(.horizontal, 20)
    }
    
    /// Card do jogador atual e saldo
    private var currentPlayerCard: some View {
        HStack(spacing: 12) {
            PlayfulMedallion(
                initial: String(currentPlayer.name.prefix(1)).uppercased(),
                color: currentPlayer.color.color,
                size: 44
            )

            VStack(alignment: .leading, spacing: 2) {
                Text(currentPlayer.name)
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundStyle(PlayfulPalette.ink)
                    .lineLimit(1)

                Text("Saldo Atual: \(currentPlayer.balance.asCurrency)")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(PlayfulPalette.cobaltText)
            }
            
            Spacer(minLength: 4)
            
            // Pílula de feedback 3D
            if let msg = feedbackSuccessMessage {
                Text(msg)
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundStyle(PlayfulPalette.yellowAccent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .playful3DSurface(.dark, cornerRadius: 999, depth: 2.5)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .playful3DSurface(.white, cornerRadius: 22, depth: 4)
        .padding(.horizontal, 20)
    }
    
    /// Seletor de amigos para transferência
    private var targetPlayerSelector: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("PAGAR PARA:")
                .font(.system(size: 10, weight: .black, design: .rounded))
                .tracking(0.8)
                .foregroundStyle(PlayfulPalette.slateText)
                .padding(.horizontal, 20)
            
            if otherPlayers.isEmpty {
                Text("Não há outros jogadores ativos.")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(PlayfulPalette.slateText)
                    .padding(.horizontal, 20)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(otherPlayers) { other in
                            let isSelected = targetPlayer?.id == other.id
                            Button {
                                HapticManager.selection()
                                SoundManager.play(.buttonTap)
                                targetPlayerId = other.id
                            } label: {
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(other.color.color)
                                        .frame(width: 11, height: 11)
                                        .overlay(Circle().stroke(Color.white, lineWidth: 1.4))
                                    Text(other.name)
                                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                                }
                                .foregroundStyle(isSelected ? .white : PlayfulPalette.ink)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                            }
                            .buttonStyle(Playful3DButtonStyle(
                                kind: isSelected ? .crimson : .white,
                                cornerRadius: 999,
                                depth: 2.5
                            ))
                            .accessibilityLabel("Pagar para \(other.name)")
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }
    
    // MARK: - Visor Noturno do Caixa (LCD)
    
    private var amountDisplay3DCard: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 3) {
                Text(selectedTab == 0 ? "VALOR NO CAIXA" : "VALOR PARA TRANSFERIR")
                    .font(.system(size: 9.5, weight: .black, design: .rounded))
                    .foregroundStyle(PlayfulPalette.yellowAccent.opacity(0.85))
                    .tracking(1.2)

                Text(currentAmount > 0 ? currentAmount.asCurrency : "R$ 0")
                    .font(.system(size: 32, weight: .heavy, design: .rounded))
                    .foregroundStyle(currentAmount > 0 ? PlayfulPalette.gold : Color.white.opacity(0.45))
                    .shadow(color: currentAmount > 0 ? PlayfulPalette.gold.opacity(0.35) : .clear, radius: 4, x: 0, y: 0)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
            }

            Spacer(minLength: 8)

            if currentAmount > 0 {
                Button {
                    keypadValueString = ""
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .black))
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 30)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .crimson, cornerRadius: 14, depth: 3))
                .accessibilityLabel("Limpar valor")
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .frame(height: 76)
        .playful3DSurface(.dark, cornerRadius: 20, depth: 4)
        .padding(.horizontal, 20)
    }
    
    // MARK: - Presets de Tabuleiro em 3D Tátil
    
    private var quickPreset3DChips: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
            presetChip(label: "+2.000 Início", isAccent: true) { appendPreset(2000) }
            presetChip(label: "+1.000") { appendPreset(1000) }
            presetChip(label: "+500 Fiança") { appendPreset(500) }
            presetChip(label: "+200 Lucros") { appendPreset(200) }
            presetChip(label: "+100 Taxa") { appendPreset(100) }
            presetChip(label: "+50") { appendPreset(50) }
        }
        .padding(.horizontal, 20)
    }

    private func presetChip(label: String, isAccent: Bool = false, action: @escaping () -> Void) -> some View {
        Button {
            SoundManager.play(.keypadTap)
            HapticManager.selection()
            action()
        } label: {
            Text(label)
                .font(.system(size: 11.5, weight: .black, design: .rounded))
                .foregroundStyle(isAccent ? .white : PlayfulPalette.ink)
                .frame(maxWidth: .infinity)
                .frame(height: 32)
                .padding(.horizontal, 4)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .buttonStyle(Playful3DButtonStyle(kind: isAccent ? .emerald : .white, cornerRadius: 14, depth: 3.5))
        .accessibilityLabel(label)
    }
    
    private func appendPreset(_ amount: Int) {
        let current = Int(keypadValueString) ?? 0
        keypadValueString = "\(current + amount)"
    }
    
    // MARK: - Teclado Numérico 3D
    
    private var keypad3DGrid: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                keypadKey("1")
                keypadKey("2")
                keypadKey("3")
            }
            HStack(spacing: 8) {
                keypadKey("4")
                keypadKey("5")
                keypadKey("6")
            }
            HStack(spacing: 8) {
                keypadKey("7")
                keypadKey("8")
                keypadKey("9")
            }
            HStack(spacing: 8) {
                keypadKey("00", isSpecial: true)
                keypadKey("0")
                backspaceKey
            }
        }
        .padding(.horizontal, 20)
    }

    private func keypadKey(_ label: String, isSpecial: Bool = false) -> some View {
        Button {
            SoundManager.play(.keypadTap)
            appendChar(label)
        } label: {
            Text(label)
                .font(.system(size: 20, weight: .heavy, design: .rounded))
                .foregroundStyle(isSpecial ? PlayfulPalette.cobaltText : PlayfulPalette.ink)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
        }
        .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 14, depth: 3.5))
        .accessibilityLabel("Tecla \(label)")
    }

    private var backspaceKey: some View {
        Button {
            SoundManager.play(.keypadTap)
            if !keypadValueString.isEmpty {
                keypadValueString.removeLast()
            }
        } label: {
            Image(systemName: "delete.backward.fill")
                .font(.system(size: 18, weight: .black))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
        }
        .buttonStyle(Playful3DButtonStyle(kind: .crimson, cornerRadius: 14, depth: 3.5))
        .accessibilityLabel("Apagar último dígito")
    }
    
    private func appendChar(_ char: String) {
        if keypadValueString.count < 9 {
            if keypadValueString == "0" {
                keypadValueString = char == "00" ? "0" : char
            } else {
                keypadValueString += char
            }
        }
    }
    
    // MARK: - Botões de Ação Principal 3D
    
    private var action3DButtonsSection: some View {
        Group {
            if selectedTab == 0 {
                HStack(spacing: 10) {
                    actionButton(
                        title: "Receber",
                        icon: "arrow.down.left",
                        kind: .emerald,
                        isDisabled: currentAmount <= 0
                    ) {
                        executeBankOperation(isPositive: true)
                    }

                    actionButton(
                        title: "Pagar",
                        icon: "arrow.up.right",
                        kind: .crimson,
                        isDisabled: currentAmount <= 0
                    ) {
                        executeBankOperation(isPositive: false)
                    }
                }
            } else {
                actionButton(
                    title: targetPlayer != nil
                    ? "Transferir \(currentAmount > 0 ? currentAmount.asCurrency : "") para \(targetPlayer!.name)"
                    : "Selecione um Jogador",
                    icon: "arrow.up.right.circle.fill",
                    kind: .crimson,
                    isDisabled: currentAmount <= 0 || targetPlayer == nil
                ) {
                    executeTransferOperation()
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private func actionButton(
        title: String,
        icon: String,
        kind: Playful3DKind,
        isDisabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            guard !isDisabled else { return }
            SoundManager.play(.moneyIn)
            action()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .black))
                Text(title)
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(isDisabled ? PlayfulPalette.slateText : .white)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
        }
        .buttonStyle(Playful3DButtonStyle(
            kind: isDisabled ? .white : kind,
            cornerRadius: 22,
            depth: isDisabled ? 2 : 4
        ))
        .disabled(isDisabled)
        .accessibilityLabel(title)
    }
    
    // MARK: - Helpers de Execução
    
    private func executeBankOperation(isPositive: Bool) {
        guard currentAmount > 0 else { return }
        let delta = isPositive ? currentAmount : -currentAmount
        withAnimation {
            viewModel.adjustBalance(for: currentPlayer.id, delta: delta)
            showFeedback(delta > 0 ? "+\(currentAmount.asCurrency)" : "-\(currentAmount.asCurrency)")
            keypadValueString = ""
        }
    }
    
    private func executeTransferOperation() {
        guard currentAmount > 0, let target = targetPlayer else { return }
        withAnimation {
            if viewModel.transferMoney(from: currentPlayer.id, to: target.id, amount: currentAmount) {
                showFeedback("Transferido \(currentAmount.asCurrency)!")
                keypadValueString = ""
            }
        }
    }
    
    private func showFeedback(_ text: String) {
        withAnimation {
            feedbackSuccessMessage = text
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation {
                feedbackSuccessMessage = nil
            }
        }
    }
}

#Preview {
    let vm = GameViewModel()
    vm.players = [
        Player(name: "Kauã", balance: 2500, color: .blue),
        Player(name: "Mariana", balance: 1400, color: .purple)
    ]
    return TransactionModalView(viewModel: vm, player: vm.players[0])
}
