//
//  PlayfulHeroCardView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Card moderno, limpo e direto do jogador ativo na mesa.
/// Focado no essencial: Quem é a vez, saldo gigante legível e seletor rápido de jogadores.
struct PlayfulHeroCardView: View {
    let player: Player
    let players: [Player]
    var properties: [Property] = []
    let onSelectPlayer: (Player) -> Void
    let onOpenCardActions: () -> Void
    
    // Propriedades do jogador ativo
    private var playerProperties: [Property] {
        properties.filter { $0.ownerId == player.id }
    }
    
    private var playerHousesCount: Int {
        playerProperties.filter { $0.housesCount < 5 }.reduce(0) { $0 + $1.housesCount }
    }
    
    private var playerHotelsCount: Int {
        playerProperties.filter { $0.housesCount == 5 }.count
    }
    
    private var netWorth: Decimal {
        var total: Decimal = player.balance
        for p in playerProperties {
            let base = p.isMortgaged ? (p.price * 0.5) : p.price
            let bld = Decimal(p.housesCount) * p.houseCost
            total += (base + bld)
        }
        return total
    }
    
    private var isLeader: Bool {
        guard !player.isBankrupt else { return false }
        let maxBalance = players.filter { !$0.isBankrupt }.map(\.balance).max() ?? 0
        return player.balance == maxBalance && players.count > 1
    }
    
    var body: some View {
        VStack(spacing: 10) {
            // Seletor Horizontal de Jogadores da Mesa (Topo)
            if players.count > 1 {
                playersQuickBar
            }
            
            // Card Principal do Jogador Ativo
            Button(action: {
                SoundManager.play(.buttonTap)
                HapticManager.impact(.medium)
                onOpenCardActions()
            }) {
                VStack(alignment: .leading, spacing: 12) {
                    // Linha Superior: Nome + Status da Vez + Coroa de Líder
                    HStack(alignment: .center, spacing: 10) {
                        // Peão Circular do Jogador
                        ZStack {
                            Circle()
                                .fill(player.color.color)
                                .frame(width: 32, height: 32)
                                .overlay(Circle().stroke(AppTheme.strokeBlack, lineWidth: 1.5))
                            
                            Text(String(player.name.prefix(1)).uppercased())
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundStyle(player.color.cardTextColor)
                        }
                        
                        VStack(alignment: .leading, spacing: 1) {
                            HStack(spacing: 6) {
                                Text(player.name)
                                    .font(.system(size: 18, weight: .black, design: .rounded))
                                    .foregroundStyle(player.color.cardTextColor)
                                    .lineLimit(1)
                                
                                if isLeader {
                                    HStack(spacing: 3) {
                                        Image(systemName: "crown.fill")
                                            .font(.system(size: 9))
                                        Text("1º LUGAR")
                                            .font(.system(size: 8.5, weight: .black))
                                    }
                                    .foregroundStyle(AppTheme.strokeBlack)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(AppTheme.actionYellow)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(AppTheme.strokeBlack, lineWidth: 1))
                                }
                                
                                if player.isBankrupt {
                                    Text("FALÊNCIA")
                                        .font(.system(size: 8.5, weight: .black))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(AppTheme.actionCoral)
                                        .clipShape(Capsule())
                                }
                            }
                            
                            Text("VEZ ATUAL")
                                .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                                .tracking(0.8)
                                .foregroundStyle(player.color.cardSubtextColor)
                        }
                        
                        Spacer()
                        
                        // Afordância discreta de toque
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(player.color.cardSubtextColor)
                            .padding(7)
                            .background(Color.white.opacity(0.16))
                            .clipShape(Circle())
                    }
                    
                    // Saldo Principal Gigante e Limpo
                    HStack(alignment: .firstTextBaseline) {
                        Text(player.balance.asCurrency)
                            .font(.system(size: 40, weight: .heavy, design: .rounded))
                            .foregroundStyle(
                                player.isBankrupt
                                ? Color.white.opacity(0.6)
                                : (player.balance >= 0 ? player.color.cardTextColor : AppTheme.actionCoral)
                            )
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .shadow(color: Color.black.opacity(0.12), radius: 1, x: 0, y: 1)
                        
                        Spacer()
                    }
                    
                    // Linha Inferior: Resumo de Imóveis e Patrimônio Líquido
                    HStack(spacing: 8) {
                        if !playerProperties.isEmpty {
                            HStack(spacing: 5) {
                                Image(systemName: "building.2.fill")
                                    .font(.system(size: 10))
                                Text("\(playerProperties.count)")
                                    .font(.system(size: 11.5, weight: .black, design: .rounded))
                                if playerHousesCount > 0 {
                                    Label("\(playerHousesCount)", systemImage: "house.fill")
                                        .font(.system(size: 10.5, weight: .bold, design: .rounded))
                                }
                                if playerHotelsCount > 0 {
                                    Label("\(playerHotelsCount)", systemImage: "building.columns.fill")
                                        .font(.system(size: 10.5, weight: .bold, design: .rounded))
                                }
                            }
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.16))
                            .clipShape(Capsule())
                        }
                        
                        Spacer()
                        
                        HStack(spacing: 3) {
                            Text("Patrimônio")
                                .font(.system(size: 10, weight: .semibold, design: .rounded))
                            Text(netWorth.asCurrency)
                                .font(.system(size: 11, weight: .black, design: .monospaced))
                        }
                        .foregroundStyle(player.color.cardSubtextColor)
                    }
                    .foregroundStyle(player.color.cardTextColor)
                }
                .padding(18)
                .background(
                    player.isBankrupt
                    ? LinearGradient(colors: [Color(white: 0.35), Color(white: 0.25)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    : player.color.cardGradient
                )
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
                        .fill(player.isBankrupt ? Color(white: 0.16) : player.color.cardDepthColor)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.Elevation.cardRadius, style: .continuous)
                                .stroke(AppTheme.strokeBlack, lineWidth: AppTheme.Elevation.outlineWidth)
                        )
                        .offset(y: AppTheme.Elevation.cardDepth)
                )
                .shadow(color: Color.black.opacity(0.14), radius: 9, x: 0, y: 5)
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - Barra Rápida de Seleção de Jogadores (Sem poluição)
    
    private var playersQuickBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(players) { p in
                    let isCurrent = p.id == player.id
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                            onSelectPlayer(p)
                            SoundManager.play(.buttonTap)
                            HapticManager.selection()
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Circle()
                                .fill(p.color.color)
                                .frame(width: 12, height: 12)
                                .overlay(Circle().stroke(AppTheme.strokeBlack, lineWidth: 1))
                            
                            Text(p.name)
                                .font(.system(size: 11.5, weight: isCurrent ? .black : .bold, design: .rounded))
                                .foregroundStyle(isCurrent ? AppTheme.strokeBlack : Color.white)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(isCurrent ? AppTheme.actionYellow : Color.white.opacity(0.18))
                        .clipShape(Capsule())
                        .overlay(
                            Capsule().stroke(
                                AppTheme.strokeBlack,
                                lineWidth: isCurrent ? AppTheme.Elevation.softOutlineWidth : 0.8
                            )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 2)
            .padding(.vertical, 2)
        }
    }
}

#Preview {
    ZStack {
        AppTheme.gamePeriwinkle.ignoresSafeArea()
        PlayfulHeroCardView(
            player: Player(name: "Kauã Vinícius", balance: 8465, color: .blue),
            players: [
                Player(name: "Kauã", balance: 8465, color: .blue),
                Player(name: "Mariana", balance: 2100, color: .purple),
                Player(name: "Lucas", balance: 950, color: .orange)
            ],
            onSelectPlayer: { _ in },
            onOpenCardActions: {}
        )
        .padding()
    }
}
