//
//  QuickRentModalView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Modal de Cobrança Rápida de Aluguel em 1 Toque com cálculo automático baseado em casas e monopólio.
struct QuickRentModalView: View {
    @Bindable var viewModel: GameViewModel
    let property: Property
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedPayerId: UUID? = nil
    @State private var companyDiceSum: Int = 7
    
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
    
    private var eligiblePayers: [Player] {
        guard let ownerId = property.ownerId else { return [] }
        return viewModel.players.filter { $0.id != ownerId && !$0.isBankrupt }
    }
    
    private var hasMonopoly: Bool {
        guard let ownerId = property.ownerId else { return false }
        return viewModel.hasMonopoly(for: property.group, playerId: ownerId)
    }
    
    private var calculatedRent: Decimal {
        guard let ownerId = property.ownerId else { return 0 }
        let companiesCount = viewModel.ownedCompaniesCount(for: ownerId)
        return property.calculateRent(
            hasMonopoly: hasMonopoly,
            diceSum: property.isCompany ? companyDiceSum : nil,
            ownedCompaniesCount: companiesCount
        )
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                PlayfulStage.properties.gradient
                    .ignoresSafeArea()
                
                VStack(spacing: 16) {
                    PlayfulPosterTitle(text: "COBRAR ALUGUEL", size: 26)
                    
                    // MARK: - 1. Cartão do Imóvel & Dono
                    propertySummaryCard
                    
                    // MARK: - 2. Visor 3D do Aluguel Calculado
                    rentDisplayCard
                    
                    // MARK: - 3. Seletor de Quem Pagará o Aluguel
                    payerSelector
                    
                    Spacer()
                    
                    // MARK: - 4. Botão de Pagamento 3D Tátil
                    PlayfulPrimaryCTA(
                        title: "Pagar Aluguel (\(calculatedRent.asCurrency))",
                        icon: "dollarsign.arrow.circlepath",
                        kind: .crimson,
                        titleColor: .white,
                        iconColor: .white,
                        isEnabled: selectedPayerId != nil
                    ) {
                        guard let payerId = selectedPayerId else { return }
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            _ = viewModel.chargeRent(propertyId: property.id, paidBy: payerId, diceSum: companyDiceSum)
                            dismiss()
                        }
                    }
                }
                .padding(20)
            }
            .navigationTitle("Cobrança de Aluguel")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancelar") {
                        dismiss()
                    }
                    .foregroundStyle(PlayfulPalette.ink)
                    .font(.subheadline.weight(.bold))
                }
            }
            .onAppear {
                selectedPayerId = eligiblePayers.first?.id
                companyDiceSum = viewModel.dice1 + viewModel.dice2
            }
        }
        .presentationDetents([.medium, .large])
    }
    
    // MARK: - Cartão do Imóvel
    
    private var propertySummaryCard: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                Circle()
                    .fill(property.group.headerColor)
                    .frame(width: 14, height: 14)
                    .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                
                Text(property.name)
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundStyle(PlayfulPalette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                Spacer()
                
                if property.isHotel {
                    Text("HOTEL 🏨")
                        .font(.system(size: 9.5, weight: .black, design: .rounded))
                        .foregroundStyle(Color.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(PlayfulPalette.crimson)
                        .clipShape(Capsule())
                } else if property.housesCount > 0 {
                    Text("\(property.housesCount) CASAS 🏠")
                        .font(.system(size: 9.5, weight: .black, design: .rounded))
                        .foregroundStyle(positiveInk)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(PlayfulPalette.emerald.opacity(0.18))
                        .clipShape(Capsule())
                } else if hasMonopoly {
                    Text("MONOPÓLIO 2x")
                        .font(.system(size: 9.5, weight: .black, design: .rounded))
                        .foregroundStyle(PlayfulPalette.inkDeep)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(PlayfulPalette.gold)
                        .clipShape(Capsule())
                }
            }
            
            Divider().overlay(PlayfulPalette.slateBorder)
            
            // Dono
            if let owner = owner {
                HStack(spacing: 8) {
                    PlayfulMedallion(
                        initial: String(owner.name.prefix(1)).uppercased(),
                        color: owner.color.color,
                        size: 28
                    )
                    
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Proprietário: \(owner.name)")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(PlayfulPalette.ink)
                        Text("Receberá o aluguel no caixa")
                            .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                            .foregroundStyle(PlayfulPalette.slateText)
                    }
                    Spacer()
                }
            }
        }
        .padding(16)
        .playful3DSurface(.white, cornerRadius: 20, depth: 4)
    }
    
    // MARK: - Visor de Aluguel
    
    private var rentDisplayCard: some View {
        ZStack {
            VStack(spacing: 2) {
                Text("VALOR EXATO DO ALUGUEL")
                    .font(.system(size: 9.5, weight: .black, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.72))
                    .tracking(1)
                
                Text(calculatedRent.asCurrency)
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundStyle(PlayfulPalette.gold)
                    .shadow(color: PlayfulPalette.gold.opacity(0.4), radius: 4)
            }
            .padding(12)
        }
        .frame(height: 78)
        .playful3DSurface(.dark, cornerRadius: 18, depth: 4)
    }
    
    // MARK: - Seletor de Pagador
    
    private var payerSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Quem caiu neste imóvel?")
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(PlayfulPalette.ink)
            
            if eligiblePayers.isEmpty {
                Text("Não há outros jogadores ativos para cobrar.")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(PlayfulPalette.slateText)
            } else {
                VStack(spacing: 6) {
                    ForEach(eligiblePayers) { player in
                        let isSelected = selectedPayerId == player.id
                        Button {
                            HapticManager.selection()
                            SoundManager.play(.buttonTap)
                            selectedPayerId = player.id
                        } label: {
                            HStack(spacing: 10) {
                                Circle()
                                    .fill(player.color.color.gradient)
                                    .frame(width: 22, height: 22)
                                    .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                                
                                Text(player.name)
                                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                                    .foregroundStyle(isSelected ? PlayfulPalette.inkDeep : PlayfulPalette.ink)
                                
                                Spacer()
                                
                                Text("Saldo: \(player.balance.asCurrency)")
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                                    .foregroundStyle(isSelected ? PlayfulPalette.inkDeep.opacity(0.75) : PlayfulPalette.slateText)
                                
                                if isSelected {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(PlayfulPalette.inkDeep)
                                }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                        }
                        .buttonStyle(Playful3DButtonStyle(
                            kind: isSelected ? .gold : .white,
                            cornerRadius: 14,
                            depth: 2.5
                        ))
                    }
                }
            }
        }
    }
}

#Preview {
    let vm = GameViewModel()
    vm.updateInitialBalance(2000)
    vm.addPlayer(name: "Lucas", color: .red)
    vm.addPlayer(name: "Mariana", color: .blue)
    let property = Property.defaultProperties()[0]
    var owned = property
    owned.ownerId = vm.players.first?.id
    return QuickRentModalView(viewModel: vm, property: owned)
}
