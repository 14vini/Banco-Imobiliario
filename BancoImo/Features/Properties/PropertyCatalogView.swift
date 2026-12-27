//
//  PropertyCatalogView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Catálogo Geral e Painel de Gestão de Imóveis e Títulos de Propriedade do Banco Imobiliário.
struct PropertyCatalogView: View {
    @Bindable var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var searchText: String = ""
    @State private var selectedFilter: PropertyFilterType = .all
    @State private var selectedPlayerIdFilter: UUID? = nil
    @State private var activePropertyForRent: Property? = nil
    
    enum PropertyFilterType: String, CaseIterable, Identifiable {
        case all = "Todos"
        case unowned = "Banco"
        case owned = "Comprados"
        case mortgaged = "Hipotecados"
        
        var id: String { rawValue }
    }
    
    private var filteredProperties: [Property] {
        var result = viewModel.properties
        
        // Filtro por Categoria
        switch selectedFilter {
        case .all:
            break
        case .unowned:
            result = result.filter { !$0.isOwned }
        case .owned:
            result = result.filter { $0.isOwned }
        case .mortgaged:
            result = result.filter { $0.isMortgaged }
        }
        
        // Filtro por Jogador Específico
        if let playerId = selectedPlayerIdFilter {
            result = result.filter { $0.ownerId == playerId }
        }
        
        // Filtro de Busca
        if !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.group.displayName.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return result
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                PlayfulStage.properties.gradient
                    .ignoresSafeArea()
                
                VStack(spacing: 12) {
                    catalogHeader
                    
                    // MARK: - 1. Métricas Rápidas do Mercado Imobiliário
                    marketSummaryCard
                        .padding(.horizontal, 16)
                    
                    // MARK: - 2. Filtros de Categoria
                    categoryFilterPicker
                        .padding(.horizontal, 16)
                    
                    // MARK: - 3. Filtro por Jogador
                    if !viewModel.players.isEmpty {
                        playerFilterChipsRow
                    }
                    
                    // MARK: - 4. Lista de Cartões de Imóveis
                    if filteredProperties.isEmpty {
                        emptyStateView
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 14) {
                                ForEach(filteredProperties) { property in
                                    PropertyCardView(
                                        viewModel: viewModel,
                                        property: property,
                                        onOpenRentCalculator: { prop in
                                            activePropertyForRent = prop
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.top, 4)
                            .padding(.bottom, 24)
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Buscar rua ou companhia...")
            .navigationTitle("Catálogo de Imóveis")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fechar") {
                        SoundManager.play(.buttonTap)
                        dismiss()
                    }
                    .font(.headline.weight(.heavy))
                    .foregroundStyle(PlayfulPalette.ink)
                }
            }
            .sheet(item: $activePropertyForRent) { property in
                QuickRentModalView(viewModel: viewModel, property: property)
            }
        }
    }
    
    // MARK: - Cabeçalho Pôster
    
    private var catalogHeader: some View {
        HStack(spacing: 10) {
            PlayfulPosterTitle(text: "IMÓVEIS", size: 30)
            Spacer()
            PlayfulMedallion(initial: "R", color: PlayfulPalette.cobalt, size: 36)
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
    }
    
    // MARK: - Métricas Resumidas da Mesa
    
    private var marketSummaryCard: some View {
        HStack(spacing: 10) {
            summaryMetricItem(
                icon: "building.2.fill",
                title: "VENDIDOS",
                value: "\(viewModel.totalPropertiesOwnedCount)/\(viewModel.properties.count)",
                color: PlayfulPalette.gold,
                darkInk: true
            )
            
            summaryMetricItem(
                icon: "house.fill",
                title: "CASAS",
                value: "\(viewModel.totalHousesBuilt)",
                color: PlayfulPalette.emerald
            )
            
            summaryMetricItem(
                icon: "building.fill",
                title: "HOTÉIS",
                value: "\(viewModel.totalHotelsBuilt)",
                color: PlayfulPalette.crimson
            )
        }
    }
    
    private func summaryMetricItem(
        icon: String,
        title: String,
        value: String,
        color: Color,
        darkInk: Bool = false
    ) -> some View {
        HStack(spacing: 7) {
            ZStack {
                Circle()
                    .fill(color)
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .black))
                    .foregroundStyle(darkInk ? PlayfulPalette.inkDeep : Color.white)
            }
            .frame(width: 26, height: 26)
            .overlay(Circle().stroke(Color.white.opacity(0.6), lineWidth: 1.5))
            
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.system(size: 8, weight: .black, design: .rounded))
                    .foregroundStyle(PlayfulPalette.slateText)
                Text(value)
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundStyle(PlayfulPalette.ink)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .playful3DSurface(.white, cornerRadius: 16, depth: 3)
    }
    
    // MARK: - Filtro de Categoria
    
    private var categoryFilterPicker: some View {
        HStack(spacing: 4) {
            ForEach(PropertyFilterType.allCases) { filter in
                let isSelected = selectedFilter == filter
                Button {
                    selectedFilter = filter
                } label: {
                    Text(filter.rawValue)
                        .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                        .foregroundStyle(isSelected ? PlayfulPalette.yellowAccent : PlayfulPalette.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                }
                .buttonStyle(Playful3DButtonStyle(
                    kind: isSelected ? .dark : .white,
                    cornerRadius: 999,
                    depth: isSelected ? 2.5 : 1.5
                ))
                .accessibilityLabel(filter.rawValue)
            }
        }
        .padding(4)
        .playful3DSurface(.white, cornerRadius: 999, depth: 3)
        .onChange(of: selectedFilter) { _, _ in
            HapticManager.selection()
            SoundManager.play(.buttonTap)
        }
    }
    
    // MARK: - Filtro por Jogador
    
    private var playerFilterChipsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // Chip "Todos os Donos"
                Button {
                    selectedPlayerIdFilter = nil
                    HapticManager.selection()
                } label: {
                    Text("Todos (\(viewModel.properties.count))")
                        .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                        .foregroundStyle(selectedPlayerIdFilter == nil ? PlayfulPalette.inkDeep : PlayfulPalette.ink)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                }
                .buttonStyle(Playful3DButtonStyle(
                    kind: selectedPlayerIdFilter == nil ? .gold : .white,
                    cornerRadius: 999,
                    depth: 2.5
                ))
                
                ForEach(viewModel.players) { player in
                    let count = viewModel.properties(for: player.id).count
                    let isSelected = selectedPlayerIdFilter == player.id
                    Button {
                        selectedPlayerIdFilter = isSelected ? nil : player.id
                        HapticManager.selection()
                    } label: {
                        HStack(spacing: 5) {
                            Circle()
                                .fill(player.color.color)
                                .frame(width: 8, height: 8)
                                .overlay(Circle().stroke(Color.white, lineWidth: 1))
                            Text("\(player.name) (\(count))")
                                .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                        }
                        .foregroundStyle(isSelected ? PlayfulPalette.inkDeep : PlayfulPalette.ink)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(Playful3DButtonStyle(
                        kind: isSelected ? .gold : .white,
                        cornerRadius: 999,
                        depth: 2.5
                    ))
                }
            }
            .padding(.horizontal, 16)
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 10) {
            Spacer()
            ZStack {
                Circle()
                    .fill(PlayfulPalette.gold.opacity(0.32))
                Image(systemName: "house.slash.fill")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(PlayfulPalette.cobaltText)
            }
            .frame(width: 66, height: 66)
            .playful3DSurface(.white, cornerRadius: 33, depth: 3)
            Text("Nenhum imóvel encontrado")
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundStyle(PlayfulPalette.ink)
            Text("Tente alterar o termo da busca ou os filtros selecionados.")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(PlayfulPalette.slateText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
    }
}

#Preview {
    let vm = GameViewModel()
    return PropertyCatalogView(viewModel: vm)
}
