//
//  PropertyCardView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Cartela de Título de Propriedade do redesign Stitch: cabeçalho de bairro saturado sobre
/// superfície 3D extrudada adaptativa, tabela de aluguéis e botões táteis de ação.
struct PropertyCardView: View {
    @Bindable var viewModel: GameViewModel
    let property: Property
    var onOpenRentCalculator: ((Property) -> Void)? = nil
    
    @State private var showActionOptions: Bool = false
    @State private var showBuyerPicker: Bool = false
    @State private var showTransferSheet: Bool = false
    @State private var transferBuyerId: UUID? = nil
    @State private var transferPriceString: String = ""
    
    private var positiveInk: Color {
        PlayfulPalette.adaptive(light: PlayfulPalette.emerald, dark: PlayfulPalette.limeAccent)
    }
    
    private var negativeInk: Color {
        PlayfulPalette.adaptive(light: PlayfulPalette.crimson, dark: Color(red: 1.0, green: 0.46, blue: 0.52))
    }
    
    private var owner: Player? {
        guard let id = property.ownerId else { return nil }
        return viewModel.players.first(where: { $0.id == id })
    }
    
    private var hasMonopoly: Bool {
        guard let ownerId = property.ownerId else { return false }
        return viewModel.hasMonopoly(for: property.group, playerId: ownerId)
    }
    
    private var otherPlayers: [Player] {
        guard let ownerId = property.ownerId else { return viewModel.players }
        return viewModel.players.filter { $0.id != ownerId && !$0.isBankrupt }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - 1. Cabeçalho Colorido do Bairro / Título
            cardHeaderView
            
            // MARK: - 2. Corpo do Título de Propriedade
            VStack(spacing: 10) {
                // Badge de Dono Atual / Status do Banco
                ownerStatusBadge
                
                // Tabela de Aluguéis e Construções
                if property.isCompany {
                    companyRentTableView
                } else {
                    standardPropertyRentTableView
                }
                
                Divider().overlay(PlayfulPalette.slateBorder)
                
                // Rodapé com Custos de Casas e Hipoteca
                propertyCostFooterView
                
                // MARK: - 3. Botões de Ação Rápida Táteis 3D
                actionButtonsRow
                    .padding(.top, 4)
            }
            .padding(14)
            .background(PlayfulPalette.surface)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .playful3DSurface(.white, cornerRadius: 20, depth: 4)
        // Sheet de Comprador (quando a propriedade está no Banco)
        .confirmationDialog(
            "Quem está comprando \(property.name)?",
            isPresented: $showBuyerPicker,
            titleVisibility: .visible
        ) {
            ForEach(viewModel.activePlayers) { player in
                
                Button("\(player.name) (\(player.balance.asCurrency))") {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        _ = viewModel.buyProperty(propertyId: property.id, by: player.id)
                    }
                }
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Valor de compra oficial: \(property.price.asCurrency)")
        }
        // Sheet de Negociação entre Jogadores
        .sheet(isPresented: $showTransferSheet) {
            propertyTransferSheet
        }
    }
    
    // MARK: - Cabeçalho do Cartão
    
    private var cardHeaderView: some View {
        ZStack {
            Rectangle()
                .fill(property.group.headerGradient)
                .frame(height: 52)
            
            VStack(spacing: 2) {
                HStack(spacing: 4) {
                    Image(systemName: property.group.iconName)
                        .font(.system(size: 9, weight: .bold))
                    Text(property.group.displayName.uppercased())
                        .font(.system(size: 8.5, weight: .black, design: .rounded))
                        .tracking(1)
                }
                .foregroundStyle(property.group.textColor.opacity(0.85))
                
                Text(property.name)
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundStyle(property.group.textColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 10)
        }
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.white.opacity(0.45))
                .frame(height: 1.5)
        }
    }
    
    // MARK: - Badge de Proprietário
    
    private var ownerStatusBadge: some View {
        HStack(spacing: 8) {
            if let owner = owner {
                HStack(spacing: 6) {
                    Circle()
                        .fill(owner.color.color.gradient)
                        .frame(width: 14, height: 14)
                        .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                    
                    Text("Dono: \(owner.name)")
                        .font(.system(size: 11.5, weight: .black, design: .rounded))
                        .foregroundStyle(PlayfulPalette.ink)
                        .lineLimit(1)
                    
                    if hasMonopoly {
                        Text("MONOPÓLIO 2x")
                            .font(.system(size: 8, weight: .black))
                            .foregroundStyle(PlayfulPalette.inkDeep)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(PlayfulPalette.gold)
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(owner.color.color.opacity(0.14))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(PlayfulPalette.slateBorder, lineWidth: 1))
            } else {
                HStack(spacing: 4) {
                    Image(systemName: "banknote.fill")
                        .font(.system(size: 10, weight: .bold))
                    Text("Disponível no Banco")
                        .font(.system(size: 11, weight: .black, design: .rounded))
                }
                .foregroundStyle(positiveInk)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(PlayfulPalette.emerald.opacity(0.18))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(PlayfulPalette.emerald.opacity(0.35), lineWidth: 1))
            }
            
            Spacer()
            
            // Indicador de Construção Atual / Hipoteca
            if property.isMortgaged {
                Text("HIPOTECADO 📄")
                    .font(.system(size: 9, weight: .black))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(PlayfulPalette.crimson)
                    .clipShape(Capsule())
            } else if property.isHotel {
                HStack(spacing: 2) {
                    Text("🏨")
                    Text("HOTEL")
                        .font(.system(size: 9, weight: .black))
                }
                .foregroundStyle(negativeInk)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(PlayfulPalette.crimson.opacity(0.18))
                .clipShape(Capsule())
            } else if property.housesCount > 0 {
                HStack(spacing: 2) {
                    ForEach(0..<property.housesCount, id: \.self) { _ in
                        Text("🏠")
                            .font(.system(size: 10))
                    }
                }
                .foregroundStyle(positiveInk)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(PlayfulPalette.emerald.opacity(0.18))
                .clipShape(Capsule())
            }
        }
    }
    
    // MARK: - Tabela de Aluguéis Padrão
    
    private var standardPropertyRentTableView: some View {
        VStack(spacing: 4) {
            rentRow(label: "Aluguel Simples (Terreno)", amount: property.baseRent, isCurrentLevel: property.housesCount == 0 && !hasMonopoly && property.isOwned)
            rentRow(label: "Com Conjunto Completo (Monopólio)", amount: property.rentWithColorGroup, isCurrentLevel: property.housesCount == 0 && hasMonopoly)
            rentRow(label: "Com 1 Casa 🏠", amount: property.rentWith1House, isCurrentLevel: property.housesCount == 1)
            rentRow(label: "Com 2 Casas 🏠🏠", amount: property.rentWith2Houses, isCurrentLevel: property.housesCount == 2)
            rentRow(label: "Com 3 Casas 🏠🏠🏠", amount: property.rentWith3Houses, isCurrentLevel: property.housesCount == 3)
            rentRow(label: "Com 4 Casas 🏠🏠🏠🏠", amount: property.rentWith4Houses, isCurrentLevel: property.housesCount == 4)
            rentRow(label: "Com Hotel 🏨", amount: property.rentWithHotel, isCurrentLevel: property.housesCount == 5, isHighlight: true)
        }
        .padding(.vertical, 2)
    }
    
    // MARK: - Tabela de Aluguéis de Companhias
    
    private var companyRentTableView: some View {
        VStack(spacing: 4) {
            rentRow(label: "Se tiver 1 Companhia de Serviço", amount: property.baseRent, isCurrentLevel: viewModel.ownedCompaniesCount(for: property.ownerId ?? UUID()) == 1)
            rentRow(label: "Se tiver 2 Companhias", amount: property.rentWith1House, isCurrentLevel: viewModel.ownedCompaniesCount(for: property.ownerId ?? UUID()) == 2)
            rentRow(label: "Se tiver 3 Companhias", amount: property.rentWith2Houses, isCurrentLevel: viewModel.ownedCompaniesCount(for: property.ownerId ?? UUID()) == 3)
            rentRow(label: "Se tiver 4 Companhias", amount: property.rentWith3Houses, isCurrentLevel: viewModel.ownedCompaniesCount(for: property.ownerId ?? UUID()) == 4)
            rentRow(label: "Se tiver 5 ou 6 Companhias", amount: property.rentWithHotel, isCurrentLevel: viewModel.ownedCompaniesCount(for: property.ownerId ?? UUID()) >= 5, isHighlight: true)
        }
        .padding(.vertical, 2)
    }
    
    private func rentRow(label: String, amount: Decimal, isCurrentLevel: Bool = false, isHighlight: Bool = false) -> some View {
        HStack {
            HStack(spacing: 4) {
                if isCurrentLevel {
                    Circle()
                        .fill(positiveInk)
                        .frame(width: 6, height: 6)
                }
                Text(label)
                    .font(.system(size: 11, weight: isCurrentLevel ? .black : (isHighlight ? .bold : .medium), design: .rounded))
                    .foregroundStyle(isCurrentLevel ? PlayfulPalette.ink : PlayfulPalette.slateText)
            }
            
            Spacer()
            
            Text(amount.asCurrency)
                .font(.system(size: 11.5, weight: isCurrentLevel ? .black : .bold, design: .monospaced))
                .foregroundStyle(isCurrentLevel ? positiveInk : (isHighlight ? negativeInk : PlayfulPalette.ink))
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2.5)
        .background(isCurrentLevel ? PlayfulPalette.emerald.opacity(0.14) : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
    
    // MARK: - Rodapé de Custos
    
    private var propertyCostFooterView: some View {
        VStack(spacing: 4) {
            HStack {
                Text("Preço do Terreno:")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(PlayfulPalette.slateText)
                Spacer()
                Text(property.price.asCurrency)
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(PlayfulPalette.ink)
            }
            
            if !property.isCompany {
                HStack {
                    Text("Custo por Casa / Hotel:")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(PlayfulPalette.slateText)
                    Spacer()
                    Text(property.houseCost.asCurrency)
                        .font(.caption.weight(.heavy))
                        .foregroundStyle(PlayfulPalette.ink)
                }
            }
            
            HStack {
                Text("Valor de Hipoteca:")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(PlayfulPalette.slateText)
                Spacer()
                Text(property.mortgageValue.asCurrency)
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(PlayfulPalette.ink)
            }
        }
    }
    
    // MARK: - Botões de Ação
    
    private var actionButtonsRow: some View {
        Group {
            if !property.isOwned {
                // Botão de Compra Direta do Banco
                Button {
                    showBuyerPicker = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "cart.fill")
                            .font(.system(size: 12, weight: .black))
                        Text("Comprar do Banco (\(property.price.asCurrency))")
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                    }
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .emerald, cornerRadius: 14, depth: 4))
            } else {
                // Ações para o Dono / Cobrança
                VStack(spacing: 8) {
                    HStack(spacing: 8) {
                        // Botão 1: Cobrar Aluguel
                        Button {
                            onOpenRentCalculator?(property)
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "dollarsign.circle.fill")
                                    .font(.system(size: 11, weight: .black))
                                Text("Cobrar")
                                    .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                            }
                            .foregroundStyle(property.isMortgaged ? PlayfulPalette.slateText : Color.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                        }
                        .buttonStyle(Playful3DButtonStyle(
                            kind: property.isMortgaged ? .white : .crimson,
                            cornerRadius: 12,
                            depth: property.isMortgaged ? 2 : 3.5
                        ))
                        .disabled(property.isMortgaged)
                        
                        // Botão 2: +Casa / +Hotel
                        if property.canBuildHouse {
                            Button {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                    _ = viewModel.buildHouse(propertyId: property.id)
                                }
                            } label: {
                                HStack(spacing: 3) {
                                    Image(systemName: "hammer.fill")
                                        .font(.system(size: 10, weight: .black))
                                    Text(property.housesCount == 4 ? "+Hotel" : "+Casa")
                                        .font(.system(size: 11, weight: .black, design: .rounded))
                                }
                                .foregroundStyle(PlayfulPalette.inkDeep)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6)
                            }
                            .buttonStyle(Playful3DButtonStyle(kind: .gold, cornerRadius: 12, depth: 3.5))
                        }
                        
                        // Botão 3: -Casa se houver construções
                        if property.canSellHouse {
                            Button {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                    _ = viewModel.sellHouse(propertyId: property.id)
                                }
                            } label: {
                                HStack(spacing: 2) {
                                    Image(systemName: "minus")
                                        .font(.system(size: 9, weight: .black))
                                    Text("Casa")
                                        .font(.system(size: 10.5, weight: .bold, design: .rounded))
                                }
                                .foregroundStyle(PlayfulPalette.ink)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6)
                            }
                            .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 12, depth: 3.5))
                        }
                    }
                    
                    // Linha Secundária: Hipotecar / Negociar
                    HStack(spacing: 8) {
                        // Hipoteca / Resgate
                        if property.isMortgaged {
                            secondaryAction(
                                icon: "checkmark.seal.fill",
                                title: "Resgatar (\(property.unmortgageCost.asCurrency))",
                                tint: positiveInk
                            ) {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                    _ = viewModel.unmortgageProperty(propertyId: property.id)
                                }
                            }
                        } else if property.canMortgage {
                            secondaryAction(
                                icon: "doc.text.fill",
                                title: "Hipotecar (+\(property.mortgageValue.asCurrency))",
                                tint: negativeInk
                            ) {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                    _ = viewModel.mortgageProperty(propertyId: property.id)
                                }
                            }
                        }
                        
                        // Transferir para amigo
                        secondaryAction(
                            icon: "arrow.left.arrow.right",
                            title: "Negociar",
                            tint: PlayfulPalette.cobaltText
                        ) {
                            showTransferSheet = true
                        }
                    }
                }
            }
        }
    }
    
    private func secondaryAction(
        icon: String,
        title: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 9.5, weight: .bold))
                Text(title)
                    .font(.system(size: 10.5, weight: .bold, design: .rounded))
            }
            .foregroundStyle(tint)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
        }
        .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 999, depth: 2.5))
    }
    
    // MARK: - Sheet de Transferência de Imóvel
    
    private var propertyTransferSheet: some View {
        NavigationStack {
            ZStack {
                PlayfulStage.properties.gradient
                    .ignoresSafeArea()
                
                VStack(spacing: 16) {
                    PlayfulPosterTitle(text: "NEGOCIAR", size: 26)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Vender \(property.name)")
                            .font(.system(size: 16, weight: .heavy, design: .rounded))
                            .foregroundStyle(PlayfulPalette.ink)
                        
                        Text("Selecione o Comprador:")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(PlayfulPalette.slateText)
                        
                        ForEach(otherPlayers) { other in
                            let isSelected = transferBuyerId == other.id
                            buyerSelectionRow(other: other, isSelected: isSelected)
                        }
                        
                        Text("Valor Acordado (R$):")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(PlayfulPalette.slateText)
                            .padding(.top, 8)
                        
                        TextField("Valor de venda (opcional)", text: $transferPriceString)
                            .keyboardType(.numberPad)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(PlayfulPalette.ink)
                            .padding(10)
                            .background(PlayfulPalette.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(PlayfulPalette.slateBorder, lineWidth: 1)
                            )
                    }
                    .padding(16)
                    .playful3DSurface(.white, cornerRadius: 20, depth: 4)
                    
                    Spacer()
                    
                    PlayfulPrimaryCTA(
                        title: "Confirmar Transferência",
                        icon: "checkmark.circle.fill",
                        kind: .emerald,
                        titleColor: .white,
                        iconColor: .white,
                        isEnabled: transferBuyerId != nil
                    ) {
                        guard let buyerId = transferBuyerId else { return }
                        let price = Decimal(string: transferPriceString) ?? 0
                        viewModel.transferProperty(propertyId: property.id, to: buyerId, price: price)
                        showTransferSheet = false
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 18)
            }
            .navigationTitle("Negociação de Imóvel")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fechar") {
                        showTransferSheet = false
                    }
                    .foregroundStyle(PlayfulPalette.ink)
                }
            }
            .onAppear {
                transferBuyerId = otherPlayers.first?.id
                transferPriceString = "\(property.price)"
            }
        }
        .presentationDetents([.medium, .large])
    }
    
    private func buyerSelectionRow(other: Player, isSelected: Bool) -> some View {
        Button {
            transferBuyerId = other.id
            HapticManager.selection()
        } label: {
            HStack(spacing: 8) {
                Circle()
                    .fill(other.color.color.gradient)
                    .frame(width: 14, height: 14)
                    .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                
                Text(other.name)
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundStyle(PlayfulPalette.ink)
                
                Spacer()
                
                Text("Saldo: \(other.balance.asCurrency)")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(PlayfulPalette.slateText)
            }
            .padding(10)
            .background(isSelected ? PlayfulPalette.gold.opacity(0.25) : PlayfulPalette.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isSelected ? PlayfulPalette.goldDeep : PlayfulPalette.slateBorder, lineWidth: isSelected ? 1.5 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    let vm = GameViewModel()
    let property = Property.defaultProperties()[0]
    return PropertyCardView(viewModel: vm, property: property)
}
