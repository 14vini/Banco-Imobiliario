//
//  TransactionHistoryView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Tela de extrato completo, estatísticas em tempo real e gráficos analíticos no redesign Stitch,
/// com filtros em pílulas 3D, pôster adaptativo e suporte a Desfazer.
struct TransactionHistoryView: View {
    let viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedTab: Int = 0 // 0: Extrato, 1: Gráficos & Estatísticas
    @State private var selectedPlayerIdFilter: UUID? = nil
    
    private var filteredTransactions: [Transaction] {
        viewModel.transactions(for: selectedPlayerIdFilter)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                PlayfulStage.transactions.gradient
                    .ignoresSafeArea()
                
                VStack(spacing: 12) {
                    PlayfulPosterTitle(text: selectedTab == 0 ? "EXTRATO" : "ESTATÍSTICAS", size: 36)

                    // MARK: - Seletor de visualização em pílulas 3D
                    viewModeSelector
                    
                    if selectedTab == 0 {
                        // MARK: - Aba 1: Extrato com Filtros
                        VStack(spacing: 12) {
                            playerFilterChips
                            
                            if filteredTransactions.isEmpty {
                                emptyStateView
                            } else {
                                ScrollView {
                                    LazyVStack(spacing: 10) {
                                        ForEach(filteredTransactions) { transaction in
                                            TransactionRowView(transaction: transaction)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.top, 4)
                                    .padding(.bottom, 20)
                                }
                            }
                        }
                    } else {
                        // MARK: - Aba 2: Gráficos Swift Charts & KPIs
                        GameChartsView(viewModel: viewModel)
                    }
                }
                .onChange(of: selectedTab) { _, _ in
                    HapticManager.selection()
                    SoundManager.play(.buttonTap)
                }
            }
            .navigationTitle(selectedTab == 0 ? "Extrato da Mesa" : "Estatísticas da Partida")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if viewModel.canUndo && selectedTab == 0 {
                        Button {
                            viewModel.undoLastTransaction()
                            SoundManager.play(.undo)
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.uturn.backward")
                                Text("Desfazer")
                            }
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(PlayfulPalette.ink)
                        }
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fechar") {
                        SoundManager.play(.buttonTap)
                        dismiss()
                    }
                    .font(.headline.weight(.bold))
                    .foregroundStyle(PlayfulPalette.ink)
                }
            }
        }
    }
    
    // MARK: - Subviews
    
    private var viewModeSelector: some View {
        HStack(spacing: 8) {
            ForEach([0, 1], id: \.self) { tab in
                Button {
                    selectedTab = tab
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: tab == 0 ? "list.clipboard" : "chart.line.uptrend.xyaxis")
                            .font(.system(size: 13, weight: .bold))
                        Text(tab == 0 ? "Extrato" : "Estatísticas & Gráficos")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                    }
                    .foregroundStyle(selectedTab == tab ? .white : PlayfulPalette.slateText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                }
                .buttonStyle(Playful3DButtonStyle(
                    kind: selectedTab == tab ? .dark : .white,
                    cornerRadius: 999,
                    depth: selectedTab == tab ? 3 : 2.5
                ))
                .accessibilityLabel(tab == 0 ? "Extrato" : "Estatísticas e Gráficos")
            }
        }
        .padding(.horizontal, 16)
    }
    
    private var playerFilterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // Chip "Todos"
                filterChip(
                    title: "Todos (\(viewModel.transactions.count))",
                    color: PlayfulPalette.limeAccent,
                    isSelected: selectedPlayerIdFilter == nil
                ) {
                    HapticManager.selection()
                    SoundManager.play(.buttonTap)
                    selectedPlayerIdFilter = nil
                }
                
                // Chips individuais por jogador
                ForEach(viewModel.players) { player in
                    let count = viewModel.transactions(for: player.id).count
                    filterChip(
                        title: "\(player.name) (\(count))",
                        color: player.color.color,
                        isSelected: selectedPlayerIdFilter == player.id
                    ) {
                        HapticManager.selection()
                        SoundManager.play(.buttonTap)
                        selectedPlayerIdFilter = player.id
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }
    
    private func filterChip(title: String, color: Color, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Circle()
                    .fill(color.gradient)
                    .frame(width: 10, height: 10)
                    .overlay(Circle().stroke(Color.white, lineWidth: 1.4))
                
                Text(title)
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
            }
            .foregroundStyle(isSelected ? .white : PlayfulPalette.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .buttonStyle(Playful3DButtonStyle(
            kind: isSelected ? .emerald : .white,
            cornerRadius: 999,
            depth: 3
        ))
        .accessibilityLabel(title)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle().fill(PlayfulPalette.gold.opacity(0.28))
                Image(systemName: "list.clipboard")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(PlayfulPalette.cobaltText)
            }
            .frame(width: 74, height: 74)
            .overlay(Circle().stroke(Color.white, lineWidth: 3))
            .playful3DSurface(.white, cornerRadius: 37, depth: 4)

            Text("Nenhuma movimentação registrada")
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundStyle(PlayfulPalette.ink)
            
            Text("As transações do banco e entre amigos aparecerão aqui automaticamente.")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(PlayfulPalette.slateText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
        .padding(.horizontal, 16)
        .playful3DSurface(.white, cornerRadius: 24, depth: 4)
    }
}

#Preview {
    let vm = GameViewModel()
    vm.players = [
        Player(name: "Kauã", balance: 3200, color: .blue),
        Player(name: "Mariana", balance: 2100, color: .purple)
    ]
    vm.transactions = [
        Transaction(type: .salary, amount: 200, receiverName: "Kauã", title: "Passou pelo Início (+200)", subtitle: "Kauã recebeu o salário do Banco"),
        Transaction(type: .bankPayment, amount: 150, senderName: "Mariana", title: "Pago ao Banco", subtitle: "Mariana pagou R$ 150 ao Banco")
    ]
    return TransactionHistoryView(viewModel: vm)
}
