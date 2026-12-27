//
//  IntegratedOperationPanel.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Painel de Operações / Maquininha 3D Integrada projetada para o iPad,
/// com teclado tátil extrudado, visor escuro com reflexo de vidro, medallions de jogador e botões de ação 3D.
struct IntegratedOperationPanel: View {
    @Bindable var viewModel: GameViewModel
    @Binding var selectedPlayerId: UUID?
    
    @State private var selectedTab: Int = 0 // 0: Banco (+ / -), 1: Pagar Amigo
    @State private var targetPlayerId: UUID? = nil
    @State private var keypadValueString: String = ""
    @State private var operationFeedbackText: String? = nil
    
    // Jogador ativo selecionado
    private var activePlayer: Player {
        if let id = selectedPlayerId, let found = viewModel.players.first(where: { $0.id == id }) {
            return found
        }
        return viewModel.players.first ?? Player(name: "Jogador", balance: 1500, color: .blue)
    }
    
    // Outros jogadores para transferência
    private var otherPlayers: [Player] {
        viewModel.players.filter { $0.id != activePlayer.id && !$0.isBankrupt }
    }
    
    private var currentAmount: Decimal {
        Decimal(string: keypadValueString) ?? 0
    }
    
    private var targetPlayer: Player? {
        otherPlayers.first(where: { $0.id == targetPlayerId }) ?? otherPlayers.first
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // MARK: - 1. Cabeçalho do Caixa Ativo
            activeAccountHeader
            
            // MARK: - 2. Seletor de Tipo (Banco / Amigo)
            Picker("Operação", selection: $selectedTab) {
                Text("Banco (+ / -)").tag(0)
                Text("Pagar a Amigo").tag(1)
            }
            .pickerStyle(.segmented)
            .tint(PlayfulPalette.cobalt)
            .onChange(of: selectedTab) { _, _ in
                HapticManager.selection()
                SoundManager.play(.buttonTap)
            }
            
            // MARK: - 3. Seletor de Destino (se for amigo)
            if selectedTab == 1 {
                targetPlayerSelectionRow
            }
            
            // MARK: - 4. Visor do Caixa 3D
            amountDisplay3DCard
            
            // MARK: - 5. Presets Rápidos de Tabuleiro
            boardGamePresets3DRow
            
            // MARK: - 6. Teclado Numérico 3D
            keypad3DGrid
            
            Spacer(minLength: 4)
            
            // MARK: - 7. Botões de Ação Principal 3D
            action3DButtonsSection
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .playful3DSurface(.white, cornerRadius: 26, depth: 5)
        .onAppear {
            if targetPlayerId == nil {
                targetPlayerId = otherPlayers.first?.id
            }
        }
    }
    
    // MARK: - Subviews
    
    private var activeAccountHeader: some View {
        HStack(spacing: 10) {
            PlayfulMedallion(
                initial: String(activePlayer.name.prefix(1)).uppercased(),
                color: activePlayer.color.color,
                size: 38
            )
            
            VStack(alignment: .leading, spacing: 1) {
                Text(activePlayer.name)
                    .font(.headline.weight(.heavy))
                    .foregroundStyle(PlayfulPalette.ink)
                
                Text("Saldo: \(activePlayer.balance.asCurrency)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(PlayfulPalette.slateText)
            }
            
            Spacer()
            
            if let feedback = operationFeedbackText {
                Text(feedback)
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundStyle(PlayfulPalette.inkDeep)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(PlayfulPalette.gold)
                    .clipShape(Capsule())
                    .transition(.scale.combined(with: .opacity))
            }
        }
    }
    
    private var targetPlayerSelectionRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Pagar para:")
                .font(.caption2.weight(.black))
                .foregroundStyle(PlayfulPalette.slateText)
                .tracking(0.5)
            
            if otherPlayers.isEmpty {
                Text("Nenhum outro jogador ativo na mesa.")
                    .font(.caption)
                    .foregroundStyle(PlayfulPalette.slateText)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(otherPlayers) { other in
                            let isTarget = targetPlayerId == other.id
                            Button {
                                HapticManager.selection()
                                SoundManager.play(.buttonTap)
                                targetPlayerId = other.id
                            } label: {
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(other.color.color)
                                        .frame(width: 12, height: 12)
                                        .overlay(Circle().strokeBorder(Color.white.opacity(0.85), lineWidth: 1))
                                    Text(other.name)
                                        .font(.caption.weight(.heavy))
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .foregroundStyle(isTarget ? .white : PlayfulPalette.ink)
                                .playful3DSurface(isTarget ? .crimson : .white, cornerRadius: 999, depth: 2)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Visor Digital 3D (LCD Screen com Reflexo de Vidro)
    
    private var amountDisplay3DCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [PlayfulPalette.darkSurface, PlayfulPalette.inkDeep],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.18), lineWidth: 1.2)
                )
                .shadow(color: PlayfulPalette.inkDeep.opacity(0.22), radius: 5, x: 0, y: 2.5)
            
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.22),
                            Color.clear,
                            Color.white.opacity(0.08)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
                .padding(2)
            
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(selectedTab == 0 ? "VALOR DA TRANSAÇÃO" : "VALOR PARA TRANSFERIR")
                        .font(.system(size: 9, weight: .black, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.65))
                        .tracking(1)
                    
                    Text(currentAmount > 0 ? currentAmount.asCurrency : "R$ 0")
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .foregroundStyle(currentAmount > 0 ? PlayfulPalette.yellowAccent : Color.white.opacity(0.4))
                        .shadow(color: currentAmount > 0 ? PlayfulPalette.yellowAccent.opacity(0.35) : Color.clear, radius: 3, x: 0, y: 0)
                        .lineLimit(1)
                        .minimumScaleFactor(0.55)
                }
                
                Spacer()
                
                if currentAmount > 0 {
                    Button {
                        SoundManager.play(.keypadTap)
                        keypadValueString = ""
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .black))
                            .foregroundStyle(.white)
                            .frame(width: 30, height: 26)
                    }
                    .buttonStyle(Playful3DButtonStyle(kind: .crimson, cornerRadius: 12, depth: 3))
                    .accessibilityLabel("Limpar valor")
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
        .frame(height: 66)
    }
    
    // MARK: - Presets de Tabuleiro
    
    private var boardGamePresets3DRow: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)], spacing: 6) {
            PlayfulPresetChip(label: "+2.000 Início", isAccent: true) { appendPreset(2000) }
            PlayfulPresetChip(label: "+1.000") { appendPreset(1000) }
            PlayfulPresetChip(label: "+500 Fiança") { appendPreset(500) }
            PlayfulPresetChip(label: "+200 Lucros") { appendPreset(200) }
            PlayfulPresetChip(label: "+100 Taxa") { appendPreset(100) }
            PlayfulPresetChip(label: "+50") { appendPreset(50) }
        }
    }
    
    private func appendPreset(_ amount: Int) {
        let current = Int(keypadValueString) ?? 0
        keypadValueString = "\(current + amount)"
    }
    
    // MARK: - Teclado Numérico 3D
    
    private var keypad3DGrid: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                PlayfulKeypadKey(label: "1") { appendChar("1") }
                PlayfulKeypadKey(label: "2") { appendChar("2") }
                PlayfulKeypadKey(label: "3") { appendChar("3") }
            }
            HStack(spacing: 6) {
                PlayfulKeypadKey(label: "4") { appendChar("4") }
                PlayfulKeypadKey(label: "5") { appendChar("5") }
                PlayfulKeypadKey(label: "6") { appendChar("6") }
            }
            HStack(spacing: 6) {
                PlayfulKeypadKey(label: "7") { appendChar("7") }
                PlayfulKeypadKey(label: "8") { appendChar("8") }
                PlayfulKeypadKey(label: "9") { appendChar("9") }
            }
            HStack(spacing: 6) {
                PlayfulKeypadKey(label: "00", isSpecial: true) { appendChar("00") }
                PlayfulKeypadKey(label: "0") { appendChar("0") }
                PlayfulBackspaceKey {
                    if !keypadValueString.isEmpty {
                        keypadValueString.removeLast()
                    }
                }
            }
        }
    }
    
    private func appendChar(_ char: String) {
        if keypadValueString.count < 8 {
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
                    PlayfulOperationActionButton(
                        title: "Receber",
                        icon: "plus.circle.fill",
                        kind: .emerald,
                        isDisabled: currentAmount <= 0
                    ) {
                        executeBankOperation(isPositive: true)
                    }
                    
                    PlayfulOperationActionButton(
                        title: "Pagar",
                        icon: "minus.circle.fill",
                        kind: .crimson,
                        isDisabled: currentAmount <= 0
                    ) {
                        executeBankOperation(isPositive: false)
                    }
                }
            } else {
                PlayfulOperationActionButton(
                    title: targetPlayer != nil
                    ? "Transferir \(currentAmount > 0 ? currentAmount.asCurrency : "") para \(targetPlayer!.name)"
                    : "Selecione o Destinatário",
                    icon: "arrow.up.right.circle.fill",
                    kind: .crimson,
                    isDisabled: currentAmount <= 0 || targetPlayer == nil
                ) {
                    executeTransferOperation()
                }
            }
        }
    }
    
    // MARK: - Helpers
    
    private func executeBankOperation(isPositive: Bool) {
        guard currentAmount > 0 else { return }
        let delta = isPositive ? currentAmount : -currentAmount
        withAnimation {
            viewModel.adjustBalance(for: activePlayer.id, delta: delta)
            showFeedback(delta > 0 ? "+\(currentAmount.asCurrency)" : "-\(currentAmount.asCurrency)")
            keypadValueString = ""
        }
    }
    
    private func executeTransferOperation() {
        guard currentAmount > 0, let target = targetPlayer else { return }
        withAnimation {
            if viewModel.transferMoney(from: activePlayer.id, to: target.id, amount: currentAmount) {
                showFeedback("Transferido!")
                keypadValueString = ""
            }
        }
    }
    
    private func showFeedback(_ text: String) {
        withAnimation {
            operationFeedbackText = text
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation {
                operationFeedbackText = nil
            }
        }
    }
}

// MARK: - Controles Táteis Adaptativos do Painel

private struct PlayfulPresetChip: View {
    let label: String
    var isAccent: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button {
            SoundManager.play(.keypadTap)
            HapticManager.selection()
            action()
        } label: {
            HStack(spacing: 4) {
                if isAccent {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 10, weight: .black))
                        .foregroundStyle(PlayfulPalette.yellowAccent)
                }
                
                Text(label)
                    .font(.system(size: 11.5, weight: .black, design: .rounded))
                    .foregroundStyle(isAccent ? .white : PlayfulPalette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity)
            .frame(height: 30)
        }
        .buttonStyle(Playful3DButtonStyle(kind: isAccent ? .emerald : .white, cornerRadius: 12, depth: 3.5))
    }
}

private struct PlayfulKeypadKey: View {
    let label: String
    var isSpecial: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button {
            SoundManager.play(.keypadTap)
            action()
        } label: {
            Text(label)
                .font(.system(size: isSpecial ? 19 : 22, weight: .black, design: .rounded))
                .foregroundStyle(isSpecial ? PlayfulPalette.cobaltText : PlayfulPalette.ink)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
        }
        .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 14, depth: 3.5))
        .accessibilityLabel("Tecla \(label)")
    }
}

private struct PlayfulBackspaceKey: View {
    let action: () -> Void
    
    var body: some View {
        Button {
            SoundManager.play(.keypadTap)
            action()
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
}

private struct PlayfulOperationActionButton: View {
    let title: String
    let icon: String
    let kind: Playful3DKind
    var isDisabled: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button {
            guard !isDisabled else { return }
            SoundManager.play(.moneyIn)
            HapticManager.impact(.medium)
            action()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .black))
                    .foregroundStyle(isDisabled ? PlayfulPalette.slateText : PlayfulPalette.yellowAccent)
                
                Text(title)
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(isDisabled ? PlayfulPalette.slateText : .white)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
        }
        .buttonStyle(Playful3DButtonStyle(kind: isDisabled ? .white : kind, cornerRadius: 18, depth: isDisabled ? 2 : 4.5))
        .disabled(isDisabled)
    }
}

#Preview {
    let vm = GameViewModel()
    vm.players = [
        Player(name: "Kauã", balance: 2500, color: .blue),
        Player(name: "Mariana", balance: 1400, color: .purple)
    ]
    return IntegratedOperationPanel(viewModel: vm, selectedPlayerId: .constant(vm.players[0].id))
        .padding()
        .background(PlayfulStage.utility.gradient)
}
