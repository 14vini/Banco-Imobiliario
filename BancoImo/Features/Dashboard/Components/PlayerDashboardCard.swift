//
//  PlayerDashboardCard.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Linha limpa e compacta do jogador no placar da mesa, em pílula 3D adaptativa.
/// Tocar no jogador seleciona-o como o jogador da vez.
struct PlayerDashboardCard: View {
    let player: Player
    var properties: [Property] = []
    let rank: Int?
    let isSelected: Bool
    let onSelect: () -> Void
    let onQuickAddSalary: () -> Void
    let onOpenActions: () -> Void
    let onToggleBankruptcy: () -> Void
    
    private var playerProperties: [Property] {
        properties.filter { $0.ownerId == player.id }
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
    
    private var alertCrimson: Color {
        PlayfulPalette.adaptive(light: PlayfulPalette.crimson, dark: Color(red: 1.0, green: 0.42, blue: 0.46))
    }
    
    var body: some View {
        Button(action: {
            SoundManager.play(.buttonTap)
            HapticManager.impact(.light)
            onSelect()
        }) {
            HStack(spacing: 10) {
                // Posição no Ranking
                if let rank = rank, !player.isBankrupt {
                    HStack(spacing: 2) {
                        if rank == 1 {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(PlayfulPalette.inkDeep)
                        }
                        Text("\(rank)º")
                            .font(.system(size: 11.5, weight: .black, design: .rounded))
                            .foregroundStyle(rank == 1 ? PlayfulPalette.inkDeep : PlayfulPalette.slateText)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(
                        rank == 1
                            ? PlayfulPalette.gold
                            : PlayfulPalette.adaptive(
                                light: Color(red: 0.94, green: 0.96, blue: 0.99),
                                dark: Color(red: 0.16, green: 0.21, blue: 0.31)
                            )
                    )
                    .clipShape(Capsule())
                    .overlay(
                        Capsule().strokeBorder(PlayfulPalette.slateBorder.opacity(0.7), lineWidth: 0.8)
                    )
                }
                
                // Avatar Token do Jogador
                PlayfulMedallion(
                    initial: String(player.name.prefix(1)).uppercased(),
                    color: player.isBankrupt ? Color.gray : player.color.color,
                    size: 32
                )
                
                // Nome e Imóveis
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 5) {
                        Text(player.name)
                            .font(.system(size: 14.5, weight: .black, design: .rounded))
                            .foregroundStyle(player.isBankrupt ? PlayfulPalette.slateText : PlayfulPalette.ink)
                            .strikethrough(player.isBankrupt, color: alertCrimson)
                            .lineLimit(1)
                        
                        if isSelected && !player.isBankrupt {
                            Text("VEZ")
                                .font(.system(size: 8, weight: .black))
                                .foregroundStyle(PlayfulPalette.inkDeep)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1.5)
                                .background(PlayfulPalette.gold)
                                .clipShape(Capsule())
                        }
                    }
                    
                    if !playerProperties.isEmpty && !player.isBankrupt {
                        Text("\(playerProperties.count) imóveis • Patr: \(netWorth.asCurrency)")
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                            .foregroundStyle(PlayfulPalette.slateText)
                            .lineLimit(1)
                    } else if player.isBankrupt {
                        Text("FALIDO")
                            .font(.system(size: 9.5, weight: .black))
                            .foregroundStyle(alertCrimson)
                    }
                }
                
                Spacer()
                
                // Saldo
                Text(player.balance.asCurrency)
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundStyle(
                        player.isBankrupt
                            ? PlayfulPalette.slateText
                            : (player.balance >= 0 ? PlayfulPalette.ink : alertCrimson)
                    )
                    .monospacedDigit()
                    .lineLimit(1)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .playful3DSurface(.white, cornerRadius: 18, depth: isSelected ? 3.5 : 2)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(PlayfulPalette.gold.opacity(isSelected ? 0.16 : 0))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(isSelected ? PlayfulPalette.goldDeep.opacity(0.55) : .clear, lineWidth: 1.6)
            )
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                onQuickAddSalary()
            } label: {
                Label("Receber +2.000", systemImage: "plus.circle.fill")
            }
            
            Button {
                onOpenActions()
            } label: {
                Label("Movimentar / Pagar", systemImage: "dollarsign.arrow.circlepath")
            }
            
            Divider()
            
            if player.isBankrupt {
                Button {
                    onToggleBankruptcy()
                } label: {
                    Label("Cancelar falência", systemImage: "checkmark.circle.fill")
                }
            } else {
                Button(role: .destructive) {
                    onToggleBankruptcy()
                } label: {
                    Label("Declarar falência", systemImage: "xmark.octagon.fill")
                }
            }
        }
    }
}

#Preview {
    ZStack {
        PlayfulStage.mesa.gradient.ignoresSafeArea()
        PlayerDashboardCard(
            player: Player(name: "Kauã Vinícius", balance: 3200, color: .blue),
            rank: 1,
            isSelected: true,
            onSelect: {},
            onQuickAddSalary: {},
            onOpenActions: {},
            onToggleBankruptcy: {}
        )
        .padding()
    }
}
