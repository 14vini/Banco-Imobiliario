//
//  CompactLeaderboardWidget.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Widget compacto posicionado ao lado do Cartão 3D que exibe os saldos de todos os jogadores
/// e destaca visualmente quem está ganhando a partida em tempo real.
struct CompactLeaderboardWidget: View {
    let players: [Player]
    var properties: [Property] = []
    let selectedPlayerId: UUID?
    let onSelectPlayer: (Player) -> Void
    
    // Jogadores ordenados por maior saldo
    private var rankedPlayers: [Player] {
        players.sorted { p1, p2 in
            if p1.isBankrupt != p2.isBankrupt {
                return !p1.isBankrupt // Não-falidos primeiro
            }
            return p1.balance > p2.balance
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // MARK: - Cabeçalho do Placar
            HStack(spacing: 6) {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 12, weight: .black))
                    .foregroundStyle(
                        PlayfulPalette.adaptive(light: PlayfulPalette.goldDeep, dark: PlayfulPalette.gold)
                    )
                
                Text("PLACAR DA MESA")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundStyle(PlayfulPalette.ink)
                    .tracking(0.8)
                
                Spacer()
                
                if let leader = rankedPlayers.first, !leader.isBankrupt {
                    HStack(spacing: 4) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(PlayfulPalette.inkDeep)
                        Text(leader.name)
                            .font(.system(size: 10, weight: .black, design: .rounded))
                            .foregroundStyle(PlayfulPalette.inkDeep)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2.5)
                    .background(PlayfulPalette.gold)
                    .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 4)
            .padding(.top, 2)
            
            // MARK: - Lista de Saldos dos Jogadores
            VStack(spacing: 5) {
                ForEach(Array(rankedPlayers.enumerated()), id: \.element.id) { index, player in
                    let isLeader = index == 0 && !player.isBankrupt
                    let isSelected = selectedPlayerId == player.id
                    
                    Button {
                        HapticManager.selection()
                        SoundManager.play(.buttonTap)
                        onSelectPlayer(player)
                    } label: {
                        HStack(spacing: 8) {
                            // Posição no Ranking / Coroa
                            ZStack {
                                Circle()
                                    .fill(
                                        isLeader
                                            ? PlayfulPalette.gold
                                            : PlayfulPalette.adaptive(
                                                light: Color(red: 0.93, green: 0.95, blue: 0.98),
                                                dark: Color(red: 0.16, green: 0.21, blue: 0.31)
                                            )
                                    )
                                    .frame(width: 20, height: 20)
                                    .overlay(
                                        Circle().strokeBorder(
                                            isLeader ? PlayfulPalette.goldDeep.opacity(0.35) : PlayfulPalette.slateBorder,
                                            lineWidth: 1
                                        )
                                    )
                                
                                if isLeader {
                                    Image(systemName: "crown.fill")
                                        .font(.system(size: 9, weight: .black))
                                        .foregroundStyle(PlayfulPalette.inkDeep)
                                } else {
                                    Text("\(index + 1)º")
                                        .font(.system(size: 9, weight: .black, design: .rounded))
                                        .foregroundStyle(PlayfulPalette.slateText)
                                }
                            }
                            
                            // Avatar Token
                            Circle()
                                .fill(player.color.color)
                                .frame(width: 14, height: 14)
                                .overlay(
                                    Circle().strokeBorder(Color.white.opacity(0.85), lineWidth: 1.2)
                                )
                            
                            // Nome e Tags
                            HStack(spacing: 4) {
                                Text(player.name)
                                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                                    .foregroundStyle(PlayfulPalette.ink)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                                
                                let propCount = properties.filter { $0.ownerId == player.id }.count
                                if propCount > 0 {
                                    HStack(spacing: 2) {
                                        Image(systemName: "building.2.fill")
                                            .font(.system(size: 7))
                                        Text("\(propCount)")
                                            .font(.system(size: 8, weight: .black))
                                    }
                                    .foregroundStyle(PlayfulPalette.slateText)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 1)
                                    .background(PlayfulPalette.slateBorder.opacity(0.45))
                                    .clipShape(Capsule())
                                }
                                
                                if isLeader {
                                    Text("LÍDER")
                                        .font(.system(size: 8, weight: .black))
                                        .foregroundStyle(PlayfulPalette.inkDeep)
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 1.5)
                                        .background(PlayfulPalette.gold)
                                        .clipShape(Capsule())
                                }
                                
                                if player.isBankrupt {
                                    Text("FALIDO")
                                        .font(.system(size: 8, weight: .black))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 1.5)
                                        .background(PlayfulPalette.crimson)
                                        .clipShape(Capsule())
                                }
                            }
                            
                            Spacer()
                            
                            // Saldo
                            Text(player.balance.asCurrency)
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundStyle(
                                    player.isBankrupt
                                        ? PlayfulPalette.slateText
                                        : (isLeader ? PlayfulPalette.cobaltText : PlayfulPalette.ink)
                                )
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(
                            isSelected
                                ? PlayfulPalette.gold.opacity(0.28)
                                : (isLeader
                                    ? PlayfulPalette.adaptive(light: Color(red: 0.97, green: 0.97, blue: 0.99), dark: Color(red: 0.16, green: 0.21, blue: 0.31))
                                    : PlayfulPalette.adaptive(light: Color(red: 0.96, green: 0.98, blue: 1.0), dark: Color(red: 0.14, green: 0.19, blue: 0.28)))
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(
                                    isSelected
                                        ? PlayfulPalette.goldDeep.opacity(0.55)
                                        : (isLeader ? PlayfulPalette.gold.opacity(0.45) : PlayfulPalette.slateBorder.opacity(0.55)),
                                    lineWidth: isSelected ? 1.6 : 1
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .top)
        .playful3DSurface(.white, cornerRadius: 22, depth: 4)
    }
}

#Preview {
    let players = [
        Player(name: "Lucas", balance: 2000, color: .red),
        Player(name: "Mariana", balance: 3200, color: .blue),
        Player(name: "Kauã", balance: 950, color: .orange)
    ]
    return CompactLeaderboardWidget(
        players: players,
        selectedPlayerId: players[1].id,
        onSelectPlayer: { _ in }
    )
    .padding()
    .background(PlayfulStage.mesa.gradient)
}
