//
//  InlineStatementCardView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Categorias temáticas de eventos do jogo para filtragem rápida do extrato.
enum StatementCategoryFilter: String, CaseIterable, Identifiable {
    case all = "Todos"
    case rents = "Aluguéis"
    case salaries = "Salários"
    case properties = "Imóveis"
    case bank = "Banco"
    
    var id: String { rawValue }
    
    func matches(_ tx: Transaction) -> Bool {
        switch self {
        case .all:
            return true
        case .rents:
            return tx.type == .rentPayment
        case .salaries:
            return tx.type == .salary
        case .properties:
            return tx.type == .propertyPurchase ||
                   tx.type == .propertySale ||
                   tx.type == .houseBuild ||
                   tx.type == .houseSell ||
                   tx.type == .propertyMortgage ||
                   tx.type == .propertyUnmortgage
        case .bank:
            return tx.type == .bankDeposit ||
                   tx.type == .bankPayment ||
                   tx.type == .initialBalance ||
                   tx.type == .bankruptcy
        }
    }
}

/// Extrato da Mesa em Tempo Real Limpo e Direto, adaptativo para claro e escuro.
struct InlineStatementCardView: View {
    @Bindable var viewModel: GameViewModel
    var onOpenFullCharts: () -> Void
    
    @State private var selectedCategory: StatementCategoryFilter = .all
    @State private var isExpanded: Bool = false
    @State private var expandedTransactionId: UUID? = nil
    
    // MARK: - Computed Properties
    
    private var filteredTransactions: [Transaction] {
        viewModel.transactions.filter { selectedCategory.matches($0) }
    }
    
    private var displayedTransactions: [Transaction] {
        isExpanded ? filteredTransactions : Array(filteredTransactions.prefix(4))
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            headerSection
            categoryFiltersBar
            
            if filteredTransactions.isEmpty {
                emptyStateView
            } else {
                VStack(spacing: 6) {
                    ForEach(displayedTransactions) { tx in
                        let isLatest = tx.id == viewModel.transactions.first?.id
                        let isRowExpanded = expandedTransactionId == tx.id
                        
                        cleanTransactionRow(tx, isLatest: isLatest, isExpanded: isRowExpanded)
                    }
                    
                    if filteredTransactions.count > 4 {
                        expandCollapseButton
                    }
                }
            }
        }
        .padding(14)
        .playful3DSurface(.white, cornerRadius: 22, depth: 4)
    }
    
    // MARK: - 1. Cabeçalho Limpo
    
    private var headerSection: some View {
        HStack(spacing: 8) {
            Image(systemName: "list.bullet.rectangle.fill")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(PlayfulPalette.cobaltText)
            
            Text("Extrato da Mesa")
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundStyle(PlayfulPalette.ink)
            
            Text("\(viewModel.transactions.count)")
                .font(.system(size: 10, weight: .black, design: .monospaced))
                .foregroundStyle(PlayfulPalette.inkDeep)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(PlayfulPalette.gold)
                .clipShape(Capsule())
            
            Spacer()
            
            Button {
                SoundManager.play(.buttonTap)
                HapticManager.selection()
                onOpenFullCharts()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(PlayfulPalette.cobaltText)
                    Text("Gráficos")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(PlayfulPalette.ink)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 4.5)
            }
            .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 999, depth: 2))
        }
    }
    
    // MARK: - 2. Filtros de Categoria
    
    private var categoryFiltersBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(StatementCategoryFilter.allCases) { category in
                    let isSelected = selectedCategory == category
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                            selectedCategory = category
                        }
                        HapticManager.selection()
                    } label: {
                        Text(category.rawValue)
                            .font(.system(size: 11, weight: isSelected ? .black : .bold, design: .rounded))
                            .foregroundStyle(isSelected ? PlayfulPalette.yellowAccent : PlayfulPalette.slateText)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .playful3DSurface(isSelected ? .dark : .white, cornerRadius: 999, depth: 2)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 2)
        }
    }
    
    // MARK: - 3. Linha Limpa de Transação (1 a 2 linhas legíveis)
    
    private func cleanTransactionRow(_ tx: Transaction, isLatest: Bool, isExpanded: Bool) -> some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    expandedTransactionId = (expandedTransactionId == tx.id) ? nil : tx.id
                }
                HapticManager.selection()
            } label: {
                HStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(txColor(tx.type).opacity(0.18))
                            .frame(width: 26, height: 26)
                            .overlay(Circle().strokeBorder(PlayfulPalette.slateBorder.opacity(0.6), lineWidth: 1))
                        
                        Image(systemName: tx.type.iconName)
                            .font(.system(size: 10.5, weight: .bold))
                            .foregroundStyle(txColor(tx.type))
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        flowActorsText(tx)
                        
                        if let prop = tx.propertyName {
                            Text(prop + (((tx.newHousesCount ?? 0) > 0) ? " • \(tx.newHousesCount!) casas" : ""))
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundStyle(PlayfulPalette.slateText)
                                .lineLimit(1)
                        }
                    }
                    
                    Spacer(minLength: 4)
                    
                    VStack(alignment: .trailing, spacing: 1) {
                        if tx.type != .bankruptcy {
                            Text(txAmountPrefix(tx.type) + tx.amount.asCurrency)
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundStyle(txAmountColor(tx.type))
                                .monospacedDigit()
                        } else {
                            Text("FALÊNCIA")
                                .font(.system(size: 10, weight: .heavy))
                                .foregroundStyle(txColor(.bankruptcy))
                        }
                        
                        Text(tx.formattedTime)
                            .font(.system(size: 9, weight: .medium, design: .monospaced))
                            .foregroundStyle(PlayfulPalette.slateText)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
            }
            .buttonStyle(.plain)
            
            if isExpanded {
                VStack(alignment: .leading, spacing: 4) {
                    Divider()
                        .padding(.horizontal, 10)
                    
                    Text(tx.subtitle)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(PlayfulPalette.ink)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                    
                    if isLatest && viewModel.canUndo {
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                viewModel.undoLastTransaction()
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.uturn.backward")
                                Text("Desfazer esta jogada")
                            }
                            .font(.system(size: 11, weight: .black, design: .rounded))
                            .foregroundStyle(PlayfulPalette.inkDeep)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                        }
                        .buttonStyle(Playful3DButtonStyle(kind: .gold, cornerRadius: 12, depth: 2.5))
                        .padding(.horizontal, 10)
                        .padding(.bottom, 6)
                    }
                }
            }
        }
        .background(
            isLatest
                ? PlayfulPalette.gold.opacity(0.16)
                : PlayfulPalette.adaptive(
                    light: Color(red: 0.97, green: 0.98, blue: 1.0),
                    dark: Color(red: 0.16, green: 0.21, blue: 0.31)
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(
                    isLatest ? PlayfulPalette.gold.opacity(0.55) : PlayfulPalette.slateBorder.opacity(0.65),
                    lineWidth: isLatest ? 1.4 : 0.8
                )
        )
    }
    
    // MARK: - Linha Direcional de Atores
    
    @ViewBuilder
    private func flowActorsText(_ tx: Transaction) -> some View {
        HStack(spacing: 4) {
            switch tx.type {
            case .salary, .bankDeposit:
                Text("Banco")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                Image(systemName: "arrow.right")
                    .font(.system(size: 8, weight: .black))
                    .foregroundStyle(PlayfulPalette.slateText)
                Text(tx.receiverName ?? "Jogador")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                
            case .bankPayment, .houseBuild, .propertyPurchase, .propertyUnmortgage:
                Text(tx.senderName ?? "Jogador")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                Image(systemName: "arrow.right")
                    .font(.system(size: 8, weight: .black))
                    .foregroundStyle(PlayfulPalette.slateText)
                Text("Banco")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                
            case .houseSell, .propertyMortgage:
                Text("Banco")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                Image(systemName: "arrow.right")
                    .font(.system(size: 8, weight: .black))
                    .foregroundStyle(PlayfulPalette.slateText)
                Text(tx.senderName ?? "Jogador")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                
            case .transfer, .rentPayment, .propertySale:
                Text(tx.senderName ?? "Jogador")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                Image(systemName: "arrow.right")
                    .font(.system(size: 8, weight: .black))
                    .foregroundStyle(PlayfulPalette.slateText)
                Text(tx.receiverName ?? "Jogador")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                
            case .bankruptcy:
                Text(tx.senderName ?? "Jogador")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                Text("faliu")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(txColor(.bankruptcy))
                
            case .initialBalance:
                Text("Início")
                    .font(.system(size: 11, weight: .heavy))
                    .foregroundStyle(PlayfulPalette.slateText)
                Image(systemName: "arrow.right")
                    .font(.system(size: 8, weight: .black))
                    .foregroundStyle(PlayfulPalette.slateText)
                Text(tx.receiverName ?? "Jogador")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
            }
        }
        .foregroundStyle(PlayfulPalette.ink)
        .lineLimit(1)
    }
    
    // MARK: - Botão Expandir / Recolher
    
    private var expandCollapseButton: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                isExpanded.toggle()
            }
            HapticManager.selection()
        } label: {
            HStack(spacing: 4) {
                Text(isExpanded ? "Mostrar menos" : "Ver todas as \(filteredTransactions.count) jogadas")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.system(size: 9, weight: .black))
            }
            .foregroundStyle(PlayfulPalette.ink)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .playful3DSurface(.white, cornerRadius: 12, depth: 2)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Estado Vazio
    
    private var emptyStateView: some View {
        Text("Nenhuma movimentação registrada")
            .font(.system(size: 12, weight: .bold, design: .rounded))
            .foregroundStyle(PlayfulPalette.slateText)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
    }
    
    // MARK: - Auxiliares de Cor
    
    private func txColor(_ type: TransactionType) -> Color {
        switch type {
        case .salary, .bankDeposit:
            return PlayfulPalette.adaptive(light: PlayfulPalette.emerald, dark: Color(red: 0.28, green: 0.86, blue: 0.62))
        case .bankPayment, .houseBuild, .propertyUnmortgage, .bankruptcy:
            return PlayfulPalette.adaptive(light: PlayfulPalette.crimson, dark: Color(red: 1.0, green: 0.44, blue: 0.48))
        case .propertyPurchase, .propertySale:
            return PlayfulPalette.cobaltText
        case .transfer, .rentPayment:
            return PlayfulPalette.adaptive(light: PlayfulPalette.cobalt, dark: Color(red: 0.55, green: 0.74, blue: 1.0))
        case .houseSell, .propertyMortgage, .initialBalance:
            return PlayfulPalette.adaptive(light: PlayfulPalette.goldDeep, dark: PlayfulPalette.gold)
        }
    }
    
    private func txAmountColor(_ type: TransactionType) -> Color {
        switch type {
        case .salary, .bankDeposit, .bankPayment, .houseBuild, .propertyPurchase, .propertyUnmortgage:
            return txColor(type)
        case .transfer, .rentPayment, .propertySale:
            return PlayfulPalette.ink
        case .initialBalance, .houseSell, .propertyMortgage, .bankruptcy:
            return PlayfulPalette.slateText
        }
    }
    
    private func txAmountPrefix(_ type: TransactionType) -> String {
        switch type {
        case .salary, .bankDeposit, .houseSell, .propertyMortgage: return "+"
        case .bankPayment, .houseBuild, .propertyPurchase, .propertyUnmortgage: return "-"
        case .transfer, .propertySale, .rentPayment, .initialBalance, .bankruptcy: return ""
        }
    }
}

#Preview {
    let vm = GameViewModel()
    vm.players = [
        Player(name: "Kauã", balance: 3200, color: .blue),
        Player(name: "Mariana", balance: 2100, color: .purple)
    ]
    vm.transactions = [
        Transaction(
            type: .rentPayment,
            amount: 350,
            senderName: "Mariana",
            receiverName: "Kauã",
            title: "Aluguel",
            subtitle: "Mariana pagou R$ 350 de aluguel para Kauã na Av. Paulista",
            propertyName: "Av. Paulista",
            newHousesCount: 2
        ),
        Transaction(
            type: .salary,
            amount: 2000,
            receiverName: "Kauã",
            title: "Salário",
            subtitle: "Kauã recebeu R$ 2.000 de salário"
        )
    ]
    return InlineStatementCardView(viewModel: vm, onOpenFullCharts: {})
        .padding()
        .background(PlayfulStage.transactions.gradient)
}
