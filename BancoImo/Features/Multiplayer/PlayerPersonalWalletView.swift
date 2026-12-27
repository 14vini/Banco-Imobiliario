//
//  PlayerPersonalWalletView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI
import MultipeerConnectivity

/// Carteira Pessoal do Jogador no iPhone conectado via Multipeer P2P à Mesa Central (iPad).
/// Permite ao jogador controlar seu saldo, propriedades, construções de casas, cobrança de aluguéis e pagamentos com um toque.
struct PlayerPersonalWalletView: View {
    @State private var multipeerService = MultipeerGameService.shared
    let onDisconnect: () -> Void
    
    // Sheets e Modais
    @State private var showPayBankSheet: Bool = false
    @State private var showReceiveBankSheet: Bool = false
    @State private var showTransferPlayerSheet: Bool = false
    @State private var selectedPropertyForAction: Property? = nil
    @State private var showUnownedPropertiesSheet: Bool = false
    @State private var activeTab: WalletTab = .myProperties
    
    enum WalletTab: String, CaseIterable {
        case myProperties = "Minhas Escrituras"
        case bankProperties = "Comprar Imóveis"
        case liveStatement = "Extrato da Mesa"
    }
    
    // Dados reativos sincronizados do Host
    private var packet: GameSyncPacket? {
        multipeerService.latestGamePacket
    }
    
    private var myPlayer: Player? {
        guard let pId = multipeerService.myClaimedPlayerId, let packet = packet else { return nil }
        return packet.players.first(where: { $0.id == pId })
    }
    
    private var myProperties: [Property] {
        guard let pId = multipeerService.myClaimedPlayerId, let packet = packet else { return [] }
        return packet.properties.filter { $0.ownerId == pId }
    }
    
    private var unownedProperties: [Property] {
        guard let packet = packet else { return [] }
        return packet.properties.filter { !$0.isOwned }
    }
    
    private var otherPlayers: [Player] {
        guard let pId = multipeerService.myClaimedPlayerId, let packet = packet else { return [] }
        return packet.players.filter { $0.id != pId && !$0.isBankrupt }
    }
    
    private var myNetWorth: Decimal {
        guard let player = myPlayer else { return 0 }
        let propsValue = myProperties.reduce(Decimal.zero) { $0 + $1.totalValuation }
        return player.balance + propsValue
    }
    
    var body: some View {
        ZStack {
            PlayfulStage.social.gradient
                .ignoresSafeArea()
            
            if let packet = packet {
                if myPlayer != nil {
                    // MARK: - Carteira Ativa do Jogador
                    walletMainContent(packet: packet)
                } else {
                    // MARK: - Seleção de Peão / Jogador
                    claimPlayerTokenSelectionView(packet: packet)
                }
            } else {
                // MARK: - Aguardando Sincronização Inicial
                waitingForSyncView
            }
        }
        .sheet(isPresented: $showPayBankSheet) {
            payBankSheetView
        }
        .sheet(isPresented: $showReceiveBankSheet) {
            receiveBankSheetView
        }
        .sheet(isPresented: $showTransferPlayerSheet) {
            transferToPlayerSheetView
        }
        .sheet(item: $selectedPropertyForAction) { prop in
            propertyDetailActionSheet(prop)
        }
    }
    
    // MARK: - 1. Conteúdo Principal da Carteira
    
    private func walletMainContent(packet: GameSyncPacket) -> some View {
        VStack(spacing: 0) {
            // Header com status da conexão e troca de peão
            walletTopBar(packet: packet)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 12)
            
            ScrollView {
                VStack(spacing: 16) {
                    // Aviso de Sala de Espera se o host ainda estiver configurando
                    if packet.isGameSetupPhase {
                        HStack(spacing: 10) {
                            ProgressView()
                                .tint(PlayfulPalette.inkDeep)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("SALA DE ESPERA")
                                    .font(.system(size: 10.5, weight: .black, design: .rounded))
                                    .foregroundStyle(PlayfulPalette.inkDeep)
                                Text("Aguardando o anfitrião iniciar a partida na Mesa...")
                                    .font(.system(size: 11.5, weight: .bold))
                                    .foregroundStyle(PlayfulPalette.inkDeep.opacity(0.75))
                            }
                            Spacer()
                        }
                        .padding(12)
                        .playful3DSurface(.gold, cornerRadius: 18, depth: 3)
                    }
                    
                    // Card 3D do Jogador com Saldo e Patrimônio
                    if let player = myPlayer {
                        playerHeroCard(player: player)
                    }
                    
                    // Feedback Dinâmico de Rolagem de Dados
                    if let bannerMsg = packet.diceBannerMessage {
                        HStack(spacing: 10) {
                            ZStack {
                                Circle()
                                    .fill(PlayfulPalette.gold)
                                Image(systemName: "die.face.5.fill")
                                    .font(.system(size: 16, weight: .black))
                                    .foregroundStyle(PlayfulPalette.inkDeep)
                            }
                            .frame(width: 32, height: 32)
                            .overlay(Circle().stroke(Color.white, lineWidth: 2))
                            
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text("DADOS NA MESA:")
                                        .font(.system(size: 9.5, weight: .black, design: .rounded))
                                        .foregroundStyle(PlayfulPalette.slateText)
                                    Text("\(packet.dice1) + \(packet.dice2) = \(packet.dice1 + packet.dice2)")
                                        .font(.system(size: 11, weight: .black, design: .rounded))
                                        .foregroundStyle(PlayfulPalette.ink)
                                }
                                
                                Text(bannerMsg)
                                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                                    .foregroundStyle(PlayfulPalette.ink)
                                    .lineLimit(1)
                            }
                            
                            Spacer()
                        }
                        .padding(10)
                        .playful3DSurface(.white, cornerRadius: 18, depth: 3.5)
                    }
                    
                    // Moedas 3D de Ações Rápidas
                    quickActionCoinsRow
                    
                    // Seletor de Abas (Minhas Escrituras / Comprar / Extrato)
                    tabSelectorHeader
                    
                    // Conteúdo da Aba Selecionada
                    Group {
                        switch activeTab {
                        case .myProperties:
                            myPropertiesTabContent
                        case .bankProperties:
                            bankPropertiesTabContent
                        case .liveStatement:
                            liveStatementTabContent(transactions: packet.transactions)
                        }
                    }
                    .padding(.bottom, 32)
                }
                .padding(.horizontal, 16)
            }
        }
    }
    
    // MARK: - Top Bar da Carteira
    
    private func walletTopBar(packet: GameSyncPacket) -> some View {
        HStack(spacing: 8) {
            // Status de Conexão com a Mesa Central
            HStack(spacing: 6) {
                Circle()
                    .fill(PlayfulPalette.emerald)
                    .frame(width: 8, height: 8)
                    .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                
                VStack(alignment: .leading, spacing: 0) {
                    Text("MESA CENTRAL")
                        .font(.system(size: 8.5, weight: .black, design: .rounded))
                        .foregroundStyle(PlayfulPalette.slateText)
                        .tracking(0.6)
                    Text(packet.hostDeviceName)
                        .font(.system(size: 11.5, weight: .black, design: .rounded))
                        .foregroundStyle(PlayfulPalette.ink)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 6)
            .playful3DSurface(.white, cornerRadius: 999, depth: 3)
            
            Spacer()
            
            // Botão Trocar Peão
            Button {
                SoundManager.play(.buttonTap)
                HapticManager.impact(.light)
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    multipeerService.releasePlayerToken()
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "person.2.badge.gearshape.fill")
                        .font(.system(size: 11, weight: .black))
                    Text("Peão")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                }
                .foregroundStyle(PlayfulPalette.inkDeep)
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
            }
            .buttonStyle(Playful3DButtonStyle(kind: .gold, cornerRadius: 999, depth: 3))
            .accessibilityLabel("Trocar peão")
            
            // Botão Sair / Desconectar
            Button {
                SoundManager.play(.buttonTap)
                HapticManager.impact(.medium)
                multipeerService.stopAllServices()
                onDisconnect()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .black))
                    .foregroundStyle(PlayfulPalette.ink)
                    .frame(width: 30, height: 30)
            }
            .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 15, depth: 3))
            .accessibilityLabel("Sair da mesa")
        }
    }
    
    // MARK: - Cartão Hero do Jogador
    
    private func playerHeroCard(player: Player) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 10) {
                PlayfulMedallion(
                    initial: String(player.name.prefix(1)).uppercased(),
                    color: player.color.color,
                    size: 44
                )
                
                PlayfulPosterTitle(text: player.name, size: 22, ink: PlayfulPalette.ink)
                
                Spacer()
                
                // Badge de Falência ou Status Ativo
                if player.isBankrupt {
                    Text("FALIDO")
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .playful3DSurface(.crimson, cornerRadius: 999, depth: 2.5)
                } else {
                    HStack(spacing: 4) {
                        Image(systemName: "building.2.fill")
                            .font(.system(size: 10, weight: .bold))
                        Text("\(myProperties.count) imóveis")
                            .font(.system(size: 11, weight: .black, design: .rounded))
                    }
                    .foregroundStyle(PlayfulPalette.inkDeep)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .playful3DSurface(.gold, cornerRadius: 999, depth: 2.5)
                }
            }
            
            // Saldo em Dinheiro
            VStack(alignment: .leading, spacing: 2) {
                Text("SALDO EM CONTA")
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundStyle(PlayfulPalette.slateText)
                    .tracking(0.8)
                
                Text(player.balance.asCurrency)
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundStyle(PlayfulPalette.ink)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            
            Divider()
                .overlay(PlayfulPalette.slateBorder)
            
            // Patrimônio Líquido Total
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text("Patrimônio Total (Dinheiro + Imóveis)")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(PlayfulPalette.slateText)
                    Text(myNetWorth.asCurrency)
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundStyle(PlayfulPalette.cobaltText)
                        .monospacedDigit()
                }
                Spacer()
            }
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [player.color.color.opacity(0.24), Color.clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .playful3DSurface(.white, cornerRadius: 24, depth: 4.5)
    }
    
    // MARK: - Moedas 3D de Ação Rápida
    
    private var quickActionCoinsRow: some View {
        VStack(spacing: 10) {
            // Linha 1: Salário Gigante (+2.000)
            Button {
                guard let pId = multipeerService.myClaimedPlayerId else { return }
                SoundManager.play(.salary)
                HapticManager.impact(.heavy)
                multipeerService.sendAction(.receiveSalary(playerId: pId, amount: 2000))
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.counterclockwise.circle.fill")
                        .font(.system(size: 18, weight: .black))
                    Text("Passou pelo Início (+R$ 2.000)")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 46)
            }
            .buttonStyle(Playful3DButtonStyle(kind: .emerald, cornerRadius: 18, depth: 4))
            .accessibilityLabel("Passou pelo Início: receber R$ 2.000")
            
            // Linha 2: 4 Ações Principais (Pagar Banco, Receber Banco, Transferir Amigo, Rolar Dados)
            HStack(spacing: 8) {
                // Pagar Banco
                quickCoinButton(
                    title: "Pagar\nBanco",
                    icon: "creditcard.fill",
                    kind: .crimson,
                    foreground: .white,
                    action: { showPayBankSheet = true }
                )
                
                // Receber Banco
                quickCoinButton(
                    title: "Receber\nBanco",
                    icon: "banknote.fill",
                    kind: .emerald,
                    foreground: .white,
                    action: { showReceiveBankSheet = true }
                )
                
                // Transferir Amigo
                quickCoinButton(
                    title: "Pagar\nAmigo",
                    icon: "paperplane.fill",
                    kind: .cobalt,
                    foreground: .white,
                    action: { showTransferPlayerSheet = true }
                )
                
                // Rolar Dados na Mesa
                quickCoinButton(
                    title: "Rolar\nDados",
                    icon: "die.face.5.fill",
                    kind: .yellow,
                    foreground: PlayfulPalette.inkDeep,
                    action: {
                        guard let pId = multipeerService.myClaimedPlayerId else { return }
                        SoundManager.play(.diceRoll)
                        HapticManager.impact(.medium)
                        multipeerService.sendAction(.rollDice(playerId: pId))
                    }
                )
            }
        }
    }
    
    private func quickCoinButton(
        title: String,
        icon: String,
        kind: Playful3DKind,
        foreground: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            SoundManager.play(.buttonTap)
            HapticManager.impact(.medium)
            action()
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .heavy))
                
                Text(title)
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
        }
        .buttonStyle(Playful3DButtonStyle(kind: kind, cornerRadius: 16, depth: 3.5))
        .accessibilityLabel(title.replacingOccurrences(of: "\n", with: " "))
    }
    
    // MARK: - Seletor de Abas
    
    private var tabSelectorHeader: some View {
        HStack(spacing: 6) {
            ForEach(WalletTab.allCases, id: \.self) { tab in
                let isSelected = activeTab == tab
                Button {
                    SoundManager.play(.buttonTap)
                    HapticManager.selection()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        activeTab = tab
                    }
                } label: {
                    Text(tab.rawValue)
                        .font(.system(size: 11.5, weight: .black, design: .rounded))
                        .foregroundStyle(isSelected ? Color.white : PlayfulPalette.slateText)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .minimumScaleFactor(0.8)
                }
                .buttonStyle(Playful3DButtonStyle(
                    kind: isSelected ? .dark : .white,
                    cornerRadius: 14,
                    depth: isSelected ? 3 : 2
                ))
                .accessibilityLabel(tab.rawValue)
            }
        }
        .padding(5)
        .playful3DSurface(.white, cornerRadius: 19, depth: 3)
    }
    
    // MARK: - Aba 1: Minhas Propriedades
    
    private var myPropertiesTabContent: some View {
        VStack(spacing: 12) {
            if myProperties.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "building.2.slash")
                        .font(.system(size: 32))
                        .foregroundStyle(PlayfulPalette.slateText)
                    Text("Você ainda não possui nenhum imóvel.")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(PlayfulPalette.slateText)
                    
                    Button {
                        withAnimation { activeTab = .bankProperties }
                    } label: {
                        Text("Ver Imóveis à Venda")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundStyle(PlayfulPalette.inkDeep)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(Playful3DButtonStyle(kind: .gold, cornerRadius: 999, depth: 3))
                }
                .padding(.vertical, 32)
                .frame(maxWidth: .infinity)
                .playful3DSurface(.white, cornerRadius: 20, depth: 3)
            } else {
                ForEach(myProperties) { prop in
                    propertyPortfolioRow(prop)
                }
            }
        }
    }
    
    private func propertyPortfolioRow(_ prop: Property) -> some View {
        Button {
            SoundManager.play(.buttonTap)
            selectedPropertyForAction = prop
        } label: {
            HStack(spacing: 12) {
                // Faixa Colorida do Bairro
                RoundedRectangle(cornerRadius: 6)
                    .fill(prop.group.headerColor)
                    .frame(width: 14, height: 48)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.7), lineWidth: 1.5))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(prop.name)
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundStyle(PlayfulPalette.ink)
                    
                    HStack(spacing: 6) {
                        if prop.isMortgaged {
                            Text("HIPOTECADO")
                                .font(.system(size: 9.5, weight: .black))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(PlayfulPalette.crimson)
                                .clipShape(Capsule())
                        } else if prop.isHotel {
                            Text("HOTEL 🏨")
                                .font(.system(size: 9.5, weight: .black))
                                .foregroundStyle(PlayfulPalette.inkDeep)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(PlayfulPalette.gold)
                                .clipShape(Capsule())
                        } else if prop.housesCount > 0 {
                            Text("\(prop.housesCount)x Casas 🏠")
                                .font(.system(size: 9.5, weight: .black))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(PlayfulPalette.emerald)
                                .clipShape(Capsule())
                        } else {
                            Text("Sem construções")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(PlayfulPalette.slateText)
                        }
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Gerenciar")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundStyle(PlayfulPalette.cobaltText)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(PlayfulPalette.cobaltText)
                }
            }
            .padding(12)
            .playful3DSurface(.white, cornerRadius: 18, depth: 3.5)
        }
        .accessibilityLabel("Gerenciar \(prop.name)")
    }
    
    // MARK: - Aba 2: Comprar Imóveis do Banco
    
    private var bankPropertiesTabContent: some View {
        VStack(spacing: 10) {
            ForEach(unownedProperties) { prop in
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(prop.group.headerColor)
                        .frame(width: 14, height: 44)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.7), lineWidth: 1.5))
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(prop.name)
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundStyle(PlayfulPalette.ink)
                        Text(prop.group.displayName)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(PlayfulPalette.slateText)
                    }
                    
                    Spacer()
                    
                    Button {
                        guard let pId = multipeerService.myClaimedPlayerId else { return }
                        SoundManager.play(.salary)
                        HapticManager.impact(.medium)
                        multipeerService.sendAction(.buyProperty(propertyId: prop.id, playerId: pId))
                    } label: {
                        HStack(spacing: 4) {
                            Text("Comprar")
                                .font(.system(size: 11, weight: .black, design: .rounded))
                            Text(prop.price.asCurrency)
                                .font(.system(size: 10.5, weight: .heavy, design: .rounded))
                        }
                        .foregroundStyle(PlayfulPalette.inkDeep)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                    }
                    .buttonStyle(Playful3DButtonStyle(kind: .gold, cornerRadius: 999, depth: 3))
                    .accessibilityLabel("Comprar \(prop.name) por \(prop.price.asCurrency)")
                }
                .padding(10)
                .playful3DSurface(.white, cornerRadius: 16, depth: 3)
            }
        }
    }
    
    // MARK: - Aba 3: Extrato da Mesa em Tempo Real
    
    private func liveStatementTabContent(transactions: [Transaction]) -> some View {
        VStack(spacing: 8) {
            if transactions.isEmpty {
                Text("Nenhuma transação registrada ainda.")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(PlayfulPalette.slateText)
                    .padding(.vertical, 24)
            } else {
                ForEach(transactions.prefix(15)) { tx in
                    HStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(PlayfulPalette.gold)
                            Image(systemName: tx.type.iconName)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(PlayfulPalette.inkDeep)
                        }
                        .frame(width: 32, height: 32)
                        .overlay(Circle().stroke(Color.white, lineWidth: 2))
                        
                        VStack(alignment: .leading, spacing: 1) {
                            Text(tx.title)
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                                .foregroundStyle(PlayfulPalette.ink)
                            Text(tx.subtitle)
                                .font(.system(size: 10.5, weight: .medium))
                                .foregroundStyle(PlayfulPalette.slateText)
                                .lineLimit(1)
                        }
                        
                        Spacer()
                        
                        if tx.amount > 0 {
                            Text(tx.amount.asCurrency)
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                                .foregroundStyle(PlayfulPalette.cobaltText)
                                .monospacedDigit()
                        }
                    }
                    .padding(10)
                    .playful3DSurface(.white, cornerRadius: 15, depth: 2.5)
                }
            }
        }
    }
    
    // MARK: - 2. Tela de Seleção do Peão / Jogador
    
    private func claimPlayerTokenSelectionView(packet: GameSyncPacket) -> some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                // Status da Mesa
                HStack(spacing: 6) {
                    Circle()
                        .fill(PlayfulPalette.emerald)
                        .frame(width: 8, height: 8)
                        .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                    Text("MESA: \(packet.hostDeviceName)")
                        .font(.system(size: 11, weight: .black, design: .rounded))
                        .foregroundStyle(PlayfulPalette.ink)
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .playful3DSurface(.white, cornerRadius: 999, depth: 3)
                
                Spacer()
                
                Button {
                    SoundManager.play(.buttonTap)
                    multipeerService.stopAllServices()
                    onDisconnect()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .black))
                        .foregroundStyle(PlayfulPalette.ink)
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 15, depth: 3))
                .accessibilityLabel("Sair da mesa")
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            
            VStack(spacing: 6) {
                PlayfulPosterTitle(text: "QUEM É VOCÊ?", size: 28, ink: PlayfulPalette.ink)
                
                Text(packet.isGameSetupPhase
                     ? "Mesa em configuração! Escolha seu peão para entrar no lobby."
                     : "Toque no seu nome para assumir sua carteira pessoal")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(PlayfulPalette.slateText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
            
            if packet.players.isEmpty {
                VStack(spacing: 12) {
                    ProgressView()
                        .tint(PlayfulPalette.cobalt)
                    Text("O anfitrião está cadastrando os jogadores na Mesa...")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(PlayfulPalette.slateText)
                }
                .padding(.vertical, 40)
                .frame(maxWidth: .infinity)
                .playful3DSurface(.white, cornerRadius: 20, depth: 3)
                .padding(.horizontal, 20)
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(packet.players) { player in
                            playerSelectionRow(player, packet: packet)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
            
            Spacer()
        }
    }
    
    private func playerSelectionRow(_ player: Player, packet: GameSyncPacket) -> some View {
        let isHost = (player.id == packet.hostPlayerId)
        let claimedDevice = packet.claimedPlayerDeviceNames[player.id]
        let isClaimedByMe = claimedDevice == multipeerService.myPeerID.displayName
        let isClaimedByOther = (claimedDevice != nil && !isClaimedByMe) || (isHost && !isClaimedByMe && claimedDevice == nil)
        
        return Button {
            guard !isClaimedByOther else { return }
            SoundManager.play(.buttonTap)
            HapticManager.impact(.medium)
            multipeerService.claimPlayerToken(player.id)
        } label: {
            HStack(spacing: 14) {
                // Avatar Token com Relevo
                PlayfulMedallion(
                    initial: String(player.name.prefix(1)).uppercased(),
                    color: isClaimedByOther ? Color.gray : player.color.color,
                    size: 42
                )
                
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(player.name)
                            .font(.system(size: 16, weight: .heavy, design: .rounded))
                            .foregroundStyle(isClaimedByOther ? PlayfulPalette.slateText : PlayfulPalette.ink)
                        
                        Circle()
                            .fill(player.color.color)
                            .frame(width: 8, height: 8)
                            .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                    }
                    
                    if isHost && !isClaimedByMe {
                        HStack(spacing: 3) {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 9))
                            Text("Anfitrião (Mesa Central)")
                                .font(.system(size: 11, weight: .heavy, design: .rounded))
                        }
                        .foregroundStyle(PlayfulPalette.cobaltText)
                    } else if let device = claimedDevice {
                        if isClaimedByMe {
                            Text("📱 Seu peão atual")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundStyle(PlayfulPalette.cobaltText)
                        } else {
                            Text("🔒 Ocupado por \(device)")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundStyle(PlayfulPalette.crimson)
                        }
                    } else {
                        Text("✨ Livre • Saldo: \(player.balance.asCurrency)")
                            .font(.system(size: 11.5, weight: .bold, design: .rounded))
                            .foregroundStyle(PlayfulPalette.cobaltText)
                    }
                }
                
                Spacer()
                
                HStack(spacing: 4) {
                    if isClaimedByOther {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 10, weight: .black))
                        Text("Ocupado")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                    } else if isClaimedByMe {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 12, weight: .bold))
                        Text("Seu Peão")
                            .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                    } else {
                        Text("Escolher")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 10, weight: .black))
                    }
                }
                .foregroundStyle(
                    isClaimedByOther ? PlayfulPalette.slateText
                    : (isClaimedByMe ? Color.white : PlayfulPalette.inkDeep)
                )
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .playful3DSurface(
                    isClaimedByOther ? .white : (isClaimedByMe ? .emerald : .gold),
                    cornerRadius: 999,
                    depth: isClaimedByOther ? 2 : 3
                )
            }
            .padding(14)
            .opacity(isClaimedByOther ? 0.72 : 1)
            .playful3DSurface(.white, cornerRadius: 20, depth: isClaimedByOther ? 2 : 3.5)
        }
        .disabled(isClaimedByOther)
        .accessibilityLabel("\(player.name), \(isClaimedByOther ? "ocupado" : "escolher peão")")
    }
    
    // MARK: - 3. Aguardando Sincronização
    
    private var waitingForSyncView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .tint(PlayfulPalette.cobalt)
                .scaleEffect(1.3)
            
            PlayfulPosterTitle(text: "Conectando à Mesa Central...", size: 20, ink: PlayfulPalette.ink)
            
            Text("Sincronizando dados em tempo real via P2P")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(PlayfulPalette.slateText)
                .multilineTextAlignment(.center)
            
            Button {
                multipeerService.stopAllServices()
                onDisconnect()
            } label: {
                Text("Cancelar")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 10)
            }
            .buttonStyle(Playful3DButtonStyle(kind: .crimson, cornerRadius: 999, depth: 3))
            .padding(.top, 4)
        }
        .padding(32)
        .frame(maxWidth: 340)
        .playful3DSurface(.white, cornerRadius: 26, depth: 4)
    }
    
    // MARK: - Modal de Ações no Imóvel (Construir, Vender Casa, Hipoteca, Cobrar Aluguel)
    
    private func propertyDetailActionSheet(_ prop: Property) -> some View {
        NavigationStack {
            ZStack {
                PlayfulStage.utility.gradient.ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // Cabeçalho da Escritura
                        VStack(spacing: 6) {
                            PlayfulPosterTitle(text: prop.name, size: 26, ink: PlayfulPalette.ink)
                            
                            Text(prop.group.displayName)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(PlayfulPalette.cobaltText)
                        }
                        .padding(.top, 10)
                        
                        VStack(spacing: 10) {
                            // Construir Casa
                            if prop.canBuildHouse {
                                actionSheetButton(
                                    title: prop.housesCount == 4 ? "Construir Hotel 🏨" : "Construir Casa 🏠",
                                    subtitle: "Custo: \(prop.houseCost.asCurrency)",
                                    icon: "hammer.fill",
                                    color: PlayfulPalette.emerald,
                                    iconForeground: .white
                                ) {
                                    guard let pId = multipeerService.myClaimedPlayerId else { return }
                                    SoundManager.play(.buttonTap)
                                    multipeerService.sendAction(.buildHouse(propertyId: prop.id, playerId: pId))
                                    selectedPropertyForAction = nil
                                }
                            }
                            
                            // Vender Casa
                            if prop.canSellHouse {
                                actionSheetButton(
                                    title: "Vender Casa (-1🏠)",
                                    subtitle: "Reembolso: \(prop.houseSellRefund.asCurrency)",
                                    icon: "arrow.down.square.fill",
                                    color: PlayfulPalette.gold,
                                    iconForeground: PlayfulPalette.inkDeep
                                ) {
                                    guard let pId = multipeerService.myClaimedPlayerId else { return }
                                    SoundManager.play(.buttonTap)
                                    multipeerService.sendAction(.sellHouse(propertyId: prop.id, playerId: pId))
                                    selectedPropertyForAction = nil
                                }
                            }
                            
                            // Hipotecar / Resgatar Hipoteca
                            if prop.isMortgaged {
                                actionSheetButton(
                                    title: "Resgatar Hipoteca",
                                    subtitle: "Pagar ao Banco: \(prop.unmortgageCost.asCurrency)",
                                    icon: "arrow.counterclockwise.circle.fill",
                                    color: PlayfulPalette.cobalt,
                                    iconForeground: .white
                                ) {
                                    guard let pId = multipeerService.myClaimedPlayerId else { return }
                                    SoundManager.play(.buttonTap)
                                    multipeerService.sendAction(.unmortgageProperty(propertyId: prop.id, playerId: pId))
                                    selectedPropertyForAction = nil
                                }
                            } else if prop.canMortgage {
                                actionSheetButton(
                                    title: "Hipotecar Imóvel 📄",
                                    subtitle: "Receber do Banco: \(prop.mortgageValue.asCurrency)",
                                    icon: "doc.plaintext.fill",
                                    color: PlayfulPalette.crimson,
                                    iconForeground: .white
                                ) {
                                    guard let pId = multipeerService.myClaimedPlayerId else { return }
                                    SoundManager.play(.buttonTap)
                                    multipeerService.sendAction(.mortgageProperty(propertyId: prop.id, playerId: pId))
                                    selectedPropertyForAction = nil
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Cobrar Aluguel de Amigo que Caiu Aqui
                        if !prop.isMortgaged && !otherPlayers.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("COBRAR ALUGUEL DE JOGADOR")
                                    .font(.system(size: 10, weight: .black, design: .rounded))
                                    .foregroundStyle(PlayfulPalette.slateText)
                                    .tracking(0.6)
                                
                                ForEach(otherPlayers) { other in
                                    Button {
                                        SoundManager.play(.salary)
                                        HapticManager.impact(.heavy)
                                        multipeerService.sendAction(.chargeRent(propertyId: prop.id, payerId: other.id, diceSum: nil))
                                        selectedPropertyForAction = nil
                                    } label: {
                                        HStack {
                                            Circle()
                                                .fill(other.color.color)
                                                .frame(width: 14, height: 14)
                                                .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                                            Text("\(other.name) caiu aqui")
                                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                                .foregroundStyle(PlayfulPalette.ink)
                                            Spacer()
                                            Text("Cobrar")
                                                .font(.system(size: 11, weight: .black, design: .rounded))
                                                .foregroundStyle(.white)
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 5)
                                                .playful3DSurface(.emerald, cornerRadius: 999, depth: 2.5)
                                        }
                                        .padding(12)
                                        .playful3DSurface(.white, cornerRadius: 16, depth: 3)
                                    }
                                    .accessibilityLabel("Cobrar aluguel de \(other.name)")
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        Spacer(minLength: 12)
                    }
                }
            }
            .navigationTitle("Ações do Imóvel")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fechar") {
                        selectedPropertyForAction = nil
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(PlayfulPalette.ink)
                }
            }
        }
    }
    
    private func actionSheetButton(
        title: String,
        subtitle: String,
        icon: String,
        color: Color,
        iconForeground: Color = .white,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(color)
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(iconForeground)
                }
                .frame(width: 36, height: 36)
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundStyle(PlayfulPalette.ink)
                    Text(subtitle)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(PlayfulPalette.slateText)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(PlayfulPalette.cobaltText)
            }
            .padding(12)
            .playful3DSurface(.white, cornerRadius: 16, depth: 3)
        }
        .accessibilityLabel("\(title). \(subtitle)")
    }
    
    // MARK: - Modais de Ajuste com Banco e Transferência
    
    @State private var customAmountInput: String = ""
    @State private var customReasonInput: String = ""
    
    private var payBankSheetView: some View {
        quickAmountModal(
            title: "Pagar ao Banco",
            isDeposit: false,
            onConfirm: { amount, reason in
                guard let pId = multipeerService.myClaimedPlayerId else { return }
                multipeerService.sendAction(.adjustBalance(playerId: pId, delta: -amount, reason: reason))
                showPayBankSheet = false
            }
        )
    }
    
    private var receiveBankSheetView: some View {
        quickAmountModal(
            title: "Receber do Banco",
            isDeposit: true,
            onConfirm: { amount, reason in
                guard let pId = multipeerService.myClaimedPlayerId else { return }
                multipeerService.sendAction(.adjustBalance(playerId: pId, delta: amount, reason: reason))
                showReceiveBankSheet = false
            }
        )
    }
    
    private func quickAmountModal(
        title: String,
        isDeposit: Bool,
        onConfirm: @escaping (Decimal, String?) -> Void
    ) -> some View {
        NavigationStack {
            ZStack {
                PlayfulStage.social.gradient.ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        PlayfulPosterTitle(text: title, size: 24, ink: PlayfulPalette.ink)
                            .padding(.top, 12)
                        
                        // Valores Rápidos
                        HStack(spacing: 8) {
                            ForEach([50, 100, 200, 500], id: \.self) { val in
                                Button {
                                    SoundManager.play(.buttonTap)
                                    onConfirm(Decimal(val), isDeposit ? "Recebido do Banco" : "Pago ao Banco")
                                } label: {
                                    Text("R$ \(val)")
                                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                                        .foregroundStyle(isDeposit ? Color.white : PlayfulPalette.inkDeep)
                                        .padding(.vertical, 11)
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(Playful3DButtonStyle(
                                    kind: isDeposit ? .emerald : .gold,
                                    cornerRadius: 14,
                                    depth: 3
                                ))
                                .accessibilityLabel("\(isDeposit ? "Receber" : "Pagar") R$ \(val)")
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Entrada de Valor Personalizado
                        VStack(alignment: .leading, spacing: 8) {
                            Text("OUTRO VALOR")
                                .font(.system(size: 10, weight: .black, design: .rounded))
                                .foregroundStyle(PlayfulPalette.slateText)
                                .tracking(0.6)
                            
                            TextField("Valor (ex: 350)", text: $customAmountInput)
                                .keyboardType(.numberPad)
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundStyle(PlayfulPalette.ink)
                                .padding(12)
                                .playful3DSurface(.white, cornerRadius: 14, depth: 3)
                            
                            TextField("Motivo (ex: Prisão / Sorte ou Revés)", text: $customReasonInput)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(PlayfulPalette.ink)
                                .padding(12)
                                .playful3DSurface(.white, cornerRadius: 14, depth: 3)
                            
                            Button {
                                if let val = Decimal(string: customAmountInput), val > 0 {
                                    SoundManager.play(.buttonTap)
                                    onConfirm(val, customReasonInput.isEmpty ? nil : customReasonInput)
                                    customAmountInput = ""
                                    customReasonInput = ""
                                }
                            } label: {
                                Text("Confirmar")
                                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                            }
                            .buttonStyle(Playful3DButtonStyle(
                                kind: isDeposit ? .emerald : .crimson,
                                cornerRadius: 16,
                                depth: 4
                            ))
                            .padding(.top, 8)
                        }
                        .padding(.horizontal, 20)
                        
                        Spacer(minLength: 12)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") {
                        showPayBankSheet = false
                        showReceiveBankSheet = false
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(PlayfulPalette.ink)
                }
            }
        }
    }
    
    @State private var selectedReceiverId: UUID? = nil
    @State private var transferAmountInput: String = ""
    
    private var transferToPlayerSheetView: some View {
        NavigationStack {
            ZStack {
                PlayfulStage.social.gradient.ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        PlayfulPosterTitle(text: "Pagar Jogador", size: 24, ink: PlayfulPalette.ink)
                            .padding(.top, 12)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("SELECIONE O DESTINATÁRIO")
                                .font(.system(size: 10, weight: .black, design: .rounded))
                                .foregroundStyle(PlayfulPalette.slateText)
                                .tracking(0.6)
                            
                            ForEach(otherPlayers) { other in
                                let isSelected = selectedReceiverId == other.id
                                Button {
                                    selectedReceiverId = other.id
                                } label: {
                                    HStack {
                                        Circle()
                                            .fill(other.color.color)
                                            .frame(width: 14, height: 14)
                                            .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                                        Text(other.name)
                                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                                            .foregroundStyle(PlayfulPalette.ink)
                                        Spacer()
                                        if isSelected {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundStyle(PlayfulPalette.cobaltText)
                                        }
                                    }
                                    .padding(12)
                                    .playful3DSurface(.white, cornerRadius: 14, depth: isSelected ? 3.5 : 2.5)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .stroke(isSelected ? PlayfulPalette.cobaltText : PlayfulPalette.slateBorder, lineWidth: isSelected ? 2 : 1)
                                    )
                                }
                                .accessibilityLabel("Selecionar \(other.name)")
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("VALOR DA TRANSFERÊNCIA")
                                .font(.system(size: 10, weight: .black, design: .rounded))
                                .foregroundStyle(PlayfulPalette.slateText)
                                .tracking(0.6)
                            
                            TextField("Valor em R$", text: $transferAmountInput)
                                .keyboardType(.numberPad)
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundStyle(PlayfulPalette.ink)
                                .padding(12)
                                .playful3DSurface(.white, cornerRadius: 14, depth: 3)
                            
                            Button {
                                guard let pId = multipeerService.myClaimedPlayerId,
                                      let targetId = selectedReceiverId,
                                      let amount = Decimal(string: transferAmountInput), amount > 0 else { return }
                                
                                SoundManager.play(.salary)
                                HapticManager.impact(.heavy)
                                multipeerService.sendAction(.transferMoney(fromPlayerId: pId, toPlayerId: targetId, amount: amount))
                                transferAmountInput = ""
                                selectedReceiverId = nil
                                showTransferPlayerSheet = false
                            } label: {
                                Text("Realizar Pagamento")
                                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                            }
                            .buttonStyle(Playful3DButtonStyle(kind: .emerald, cornerRadius: 16, depth: 4))
                            .padding(.top, 6)
                        }
                        .padding(.horizontal, 20)
                        
                        Spacer(minLength: 12)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") {
                        showTransferPlayerSheet = false
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(PlayfulPalette.ink)
                }
            }
        }
    }
}

#Preview {
    PlayerPersonalWalletView(onDisconnect: {})
}
