//
//  PlayfulHeroCardView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Card moderno, limpo e direto do jogador ativo na mesa no estilo Stitch.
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
    
    private var cardFaceGradient: LinearGradient {
        player.isBankrupt
            ? LinearGradient(colors: [Color(white: 0.38), Color(white: 0.26)], startPoint: .topLeading, endPoint: .bottomTrailing)
            : player.color.cardGradient
    }

    private var cardPrimaryInk: Color {
        player.isBankrupt ? .white : player.color.cardTextColor
    }

    private var cardSecondaryInk: Color {
        player.isBankrupt ? Color.white.opacity(0.78) : player.color.cardSubtextColor
    }
    
    var body: some View {
        VStack(spacing: 10) {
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
                        ZStack {
                            Circle()
                                .fill(player.color.color)
                                .frame(width: 32, height: 32)
                                .overlay(Circle().strokeBorder(Color.white.opacity(0.85), lineWidth: 1.5))
                            
                            Text(String(player.name.prefix(1)).uppercased())
                                .font(.system(size: 14, weight: .black, design: .rounded))
                                .foregroundStyle(player.color.cardTextColor)
                        }
                        
                        VStack(alignment: .leading, spacing: 1) {
                            HStack(spacing: 6) {
                                Text(player.name)
                                    .font(.system(size: 18, weight: .black, design: .rounded))
                                    .foregroundStyle(cardPrimaryInk)
                                    .lineLimit(1)
                                
                                if isLeader {
                                    HStack(spacing: 3) {
                                        Image(systemName: "crown.fill")
                                            .font(.system(size: 9))
                                        Text("1º LUGAR")
                                            .font(.system(size: 8.5, weight: .black))
                                    }
                                    .foregroundStyle(PlayfulPalette.inkDeep)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(PlayfulPalette.gold)
                                    .clipShape(Capsule())
                                }
                                
                                if player.isBankrupt {
                                    Text("FALÊNCIA")
                                        .font(.system(size: 8.5, weight: .black))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(PlayfulPalette.crimson)
                                        .clipShape(Capsule())
                                }
                            }
                            
                            Text("VEZ ATUAL")
                                .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                                .tracking(0.8)
                                .foregroundStyle(cardSecondaryInk)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(cardSecondaryInk)
                            .padding(7)
                            .background(Color.white.opacity(0.20))
                            .clipShape(Circle())
                    }
                    
                    // Saldo Principal Gigante e Limpo
                    HStack(alignment: .firstTextBaseline) {
                        Text(player.balance.asCurrency)
                            .font(.system(size: 40, weight: .heavy, design: .rounded))
                            .foregroundStyle(
                                player.isBankrupt
                                    ? Color.white.opacity(0.7)
                                    : (player.balance >= 0
                                        ? player.color.cardTextColor
                                        : (player.color == .yellow ? PlayfulPalette.inkDeep : .white))
                            )
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .playfulBalancePop(trigger: player.balance)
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
                            .background(Color.white.opacity(0.20))
                            .clipShape(Capsule())
                        }
                        
                        Spacer()
                        
                        HStack(spacing: 3) {
                            Text("Patrimônio")
                                .font(.system(size: 10, weight: .semibold, design: .rounded))
                            Text(netWorth.asCurrency)
                                .font(.system(size: 11, weight: .black, design: .monospaced))
                        }
                        .foregroundStyle(cardSecondaryInk)
                    }
                    .foregroundStyle(cardPrimaryInk)
                }
                .padding(18)
                .background(cardFaceGradient)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.75), lineWidth: 2.5)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.45), Color.clear],
                                startPoint: .topLeading,
                                endPoint: .center
                            ),
                            lineWidth: 1.5
                        )
                        .padding(1)
                )
                .playful3DSurface(.white, cornerRadius: 22, depth: 6)
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - Barra Rápida de Seleção de Jogadores
    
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
                                .overlay(Circle().strokeBorder(Color.white.opacity(0.85), lineWidth: 1))
                            
                            Text(p.name)
                                .font(.system(size: 11.5, weight: isCurrent ? .black : .bold, design: .rounded))
                                .foregroundStyle(isCurrent ? PlayfulPalette.inkDeep : PlayfulPalette.ink)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(Playful3DButtonStyle(kind: isCurrent ? .gold : .white, cornerRadius: 999, depth: 2.5))
                }
            }
            .padding(.horizontal, 2)
            .padding(.vertical, 2)
        }
    }
}

#Preview {
    ZStack {
        PlayfulStage.mesa.gradient.ignoresSafeArea()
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
