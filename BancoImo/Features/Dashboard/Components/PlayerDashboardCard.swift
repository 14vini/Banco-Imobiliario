//
//  PlayerDashboardCard.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Linha limpa e compacta do jogador no placar da mesa.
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
                                .foregroundStyle(AppTheme.strokeBlack)
                        }
                        Text("\(rank)º")
                            .font(.system(size: 11.5, weight: .black, design: .rounded))
                            .foregroundStyle(rank == 1 ? AppTheme.strokeBlack : AppTheme.textSecondary)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(rank == 1 ? AppTheme.actionYellow : Color.black.opacity(0.05))
                    .clipShape(Capsule())
                    .overlay(
                        Capsule().stroke(AppTheme.strokeBlack, lineWidth: rank == 1 ? 1.4 : 0.8)
                    )
                }
                
                // Avatar Token do Jogador
                ZStack {
                    Circle()
                        .fill(player.isBankrupt ? Color.gray.gradient : player.color.color.gradient)
                        .frame(width: 32, height: 32)
                        .overlay(Circle().stroke(AppTheme.strokeBlack, lineWidth: 1.5))
                    
                    Text(String(player.name.prefix(1)).uppercased())
                        .font(.system(size: 14, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }
                
                // Nome e Imóveis
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 5) {
                        Text(player.name)
                            .font(.system(size: 14.5, weight: .black, design: .rounded))
                            .foregroundStyle(player.isBankrupt ? .secondary : AppTheme.textPrimary)
                            .strikethrough(player.isBankrupt, color: .red)
                            .lineLimit(1)
                        
                        if isSelected && !player.isBankrupt {
                            Text("VEZ")
                                .font(.system(size: 8, weight: .black))
                                .foregroundStyle(AppTheme.strokeBlack)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1.5)
                                .background(AppTheme.actionYellow)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(AppTheme.strokeBlack, lineWidth: 0.8))
                        }
                    }
                    
                    if !playerProperties.isEmpty && !player.isBankrupt {
                        Text("\(playerProperties.count) imóveis • Patr: \(netWorth.asCurrency)")
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                            .foregroundStyle(AppTheme.textSecondary)
                            .lineLimit(1)
                    } else if player.isBankrupt {
                        Text("FALIDO")
                            .font(.system(size: 9.5, weight: .black))
                            .foregroundStyle(AppTheme.actionCoral)
                    }
                }
                
                Spacer()
                
                // Saldo
                Text(player.balance.asCurrency)
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundStyle(
                        player.isBankrupt
                        ? Color.secondary
                        : (player.balance >= 0 ? AppTheme.textPrimary : Color.red)
                    )
                    .monospacedDigit()
                    .lineLimit(1)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(isSelected ? Color.white : Color.white.opacity(0.85))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isSelected ? AppTheme.actionYellowDark : AppTheme.strokeBlack.opacity(0.15), lineWidth: isSelected ? 2.0 : 1.0)
            )
            .shadow(color: Color.black.opacity(isSelected ? 0.08 : 0.02), radius: 3, y: 1.5)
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
