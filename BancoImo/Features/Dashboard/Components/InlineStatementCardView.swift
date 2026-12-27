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

/// Extrato da Mesa em Tempo Real Limpo e Direto (Sem poluição ou excesso de textos).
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
            // Cabeçalho Limpo
            headerSection
            
            // Filtros Rápidos de Categoria
            categoryFiltersBar
            
            // Linhas do Extrato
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
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Elevation.cardRadius, style: .continuous))
        .overlay(
            ZStack {
                RoundedRectangle(cornerRadius: AppTheme.Elevation.cardRadius, style: .continuous)
                    .stroke(AppTheme.strokeBlack, lineWidth: AppTheme.Elevation.outlineWidth)
                RoundedRectangle(cornerRadius: AppTheme.Elevation.cardRadius, style: .continuous)
                    .stroke(AppTheme.Elevation.specular, lineWidth: 1)
                    .padding(1)
            }
        )
        .background(
            RoundedRectangle(cornerRadius: AppTheme.Elevation.cardRadius, style: .continuous)
                .fill(AppTheme.Elevation.surfaceDepth)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Elevation.cardRadius, style: .continuous)
                        .stroke(AppTheme.strokeBlack, lineWidth: AppTheme.Elevation.outlineWidth)
                )
                .offset(y: AppTheme.Elevation.cardDepth)
        )
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
    }
    
    // MARK: - 1. Cabeçalho Limpo
    
    private var headerSection: some View {
        HStack(spacing: 8) {
            Image(systemName: "list.bullet.rectangle.fill")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(AppTheme.actionPurple)
            
            Text("Extrato da Mesa")
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundStyle(AppTheme.strokeBlack)
            
            Text("\(viewModel.transactions.count)")
                .font(.system(size: 10, weight: .black, design: .monospaced))
                .foregroundStyle(AppTheme.strokeBlack)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(AppTheme.actionYellow)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(AppTheme.strokeBlack, lineWidth: 1))
            
            Spacer()
            
            Button {
                SoundManager.play(.buttonTap)
                HapticManager.selection()
                onOpenFullCharts()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 11, weight: .bold))
                    Text("Gráficos")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                }
                .foregroundStyle(AppTheme.strokeBlack)
                .padding(.horizontal, 9)
                .padding(.vertical, 4.5)
                .background(Color.white)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(AppTheme.strokeBlack, lineWidth: 1.2))
            }
            .buttonStyle(.plain)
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
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4.5)
                            .background(isSelected ? AppTheme.actionYellow : Color.black.opacity(0.045))
                            .foregroundStyle(AppTheme.strokeBlack)
                            .clipShape(Capsule())
                            .overlay(
                                Capsule().stroke(
                                    AppTheme.strokeBlack,
                                    lineWidth: isSelected ? AppTheme.Elevation.softOutlineWidth : 0.6
                                )
                            )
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
                    // Ícone de tipo
                    ZStack {
                        Circle()
                            .fill(txColor(tx.type).opacity(0.18))
                            .frame(width: 26, height: 26)
                            .overlay(Circle().stroke(AppTheme.strokeBlack, lineWidth: 1))
                        
                        Image(systemName: tx.type.iconName)
                            .font(.system(size: 10.5, weight: .bold))
                            .foregroundStyle(txColor(tx.type))
                    }
                    
                    // Texto Principal: Quem ➔ Quem
                    VStack(alignment: .leading, spacing: 2) {
                        flowActorsText(tx)
                        
                        // Detalhe secundário sutil (apenas se for imóvel)
                        if let prop = tx.propertyName {
                            Text(prop + (((tx.newHousesCount ?? 0) > 0) ? " • \(tx.newHousesCount!) casas" : ""))
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundStyle(AppTheme.inkSecondary)
                                .lineLimit(1)
                        }
                    }
                    
                    Spacer(minLength: 4)
                    
                    // Valor e Horário
                    VStack(alignment: .trailing, spacing: 1) {
                        if tx.type != .bankruptcy {
                            Text(txAmountPrefix(tx.type) + tx.amount.asCurrency)
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundStyle(txAmountColor(tx.type))
                                .monospacedDigit()
                        } else {
                            Text("FALÊNCIA")
                                .font(.system(size: 10, weight: .heavy))
                                .foregroundStyle(AppTheme.actionCoral)
                        }
                        
                        Text(tx.formattedTime)
                            .font(.system(size: 9, weight: .medium, design: .monospaced))
                            .foregroundStyle(AppTheme.inkSecondary)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
            }
            .buttonStyle(.plain)
            
            // Detalhe Expansível ao Tocar (Sem enrolação)
            if isExpanded {
                VStack(alignment: .leading, spacing: 4) {
                    Divider()
                        .padding(.horizontal, 10)
                    
                    Text(tx.subtitle)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(AppTheme.strokeBlack)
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
                            .foregroundStyle(AppTheme.strokeBlack)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(AppTheme.actionYellow)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(AppTheme.strokeBlack, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 10)
                        .padding(.bottom, 6)
                    }
                }
            }
        }
        .background(isLatest ? AppTheme.actionYellow.opacity(0.1) : Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(isLatest ? AppTheme.actionYellowDark : AppTheme.strokeBlack.opacity(0.14), lineWidth: isLatest ? 1.6 : 0.8)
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
                    .foregroundStyle(AppTheme.inkSecondary)
                Text(tx.receiverName ?? "Jogador")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                
            case .bankPayment, .houseBuild, .propertyPurchase, .propertyUnmortgage:
                Text(tx.senderName ?? "Jogador")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                Image(systemName: "arrow.right")
                    .font(.system(size: 8, weight: .black))
                    .foregroundStyle(AppTheme.inkSecondary)
                Text("Banco")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                
            case .houseSell, .propertyMortgage:
                Text("Banco")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                Image(systemName: "arrow.right")
                    .font(.system(size: 8, weight: .black))
                    .foregroundStyle(AppTheme.inkSecondary)
                Text(tx.senderName ?? "Jogador")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                
            case .transfer, .rentPayment, .propertySale:
                Text(tx.senderName ?? "Jogador")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                Image(systemName: "arrow.right")
                    .font(.system(size: 8, weight: .black))
                    .foregroundStyle(AppTheme.inkSecondary)
                Text(tx.receiverName ?? "Jogador")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                
            case .bankruptcy:
                Text(tx.senderName ?? "Jogador")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                Text("faliu")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(AppTheme.actionCoral)
                
            case .initialBalance:
                Text("Início")
                    .font(.system(size: 11, weight: .heavy))
                    .foregroundStyle(AppTheme.inkSecondary)
                Image(systemName: "arrow.right")
                    .font(.system(size: 8, weight: .black))
                    .foregroundStyle(AppTheme.inkSecondary)
                Text(tx.receiverName ?? "Jogador")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
            }
        }
        .foregroundStyle(AppTheme.strokeBlack)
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
            .foregroundStyle(AppTheme.strokeBlack)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(Color.black.opacity(0.03))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(AppTheme.strokeBlack.opacity(0.15), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Estado Vazio
    
    private var emptyStateView: some View {
        Text("Nenhuma movimentação registrada")
            .font(.system(size: 12, weight: .bold, design: .rounded))
            .foregroundStyle(AppTheme.inkSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
    }
    
    // MARK: - Auxiliares de Cor
    
    private func txColor(_ type: TransactionType) -> Color {
        switch type {
        case .salary, .bankDeposit: return AppTheme.actionGreen
        case .bankPayment, .houseBuild, .propertyUnmortgage: return AppTheme.actionCoral
        case .propertyPurchase, .propertySale: return AppTheme.actionBlue
        case .transfer, .rentPayment: return AppTheme.actionPurple
        case .houseSell, .propertyMortgage, .initialBalance: return AppTheme.actionYellow
        case .bankruptcy: return Color.red
        }
    }
    
    private func txAmountColor(_ type: TransactionType) -> Color {
        switch type {
        case .salary, .bankDeposit: return AppTheme.actionGreen
        case .bankPayment, .houseBuild, .propertyPurchase, .propertyUnmortgage: return AppTheme.actionCoral
        case .transfer, .rentPayment, .propertySale: return AppTheme.strokeBlack
        case .initialBalance, .houseSell, .propertyMortgage: return AppTheme.inkSecondary
        case .bankruptcy: return Color.gray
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
        .background(AppTheme.canvasBackground)
}
