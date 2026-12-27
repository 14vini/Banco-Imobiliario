//
//  GameDashboardView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Dashboard principal da partida com o redesign Stitch: gradientes adaptativos, pílulas 3D extrudadas,
/// suporte adaptativo para iPad e iPhone, cartão hero, console de ações em relevo,
/// cronômetro, áudio FX e desfazer.
struct GameDashboardView: View {
    @Bindable var viewModel: GameViewModel
    
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    // Jogador atualmente selecionado na rodada
    @State private var selectedPlayerId: UUID? = nil
    
    // Modal de transação para iPhone ou toque detalhado
    @State private var activePlayerForTransaction: Player? = nil
    
    // Sheet de Extrato Geral e Gráficos
    @State private var showTransactionHistory: Bool = false
    
    // Sheet de Gestão de Imóveis & Títulos de Propriedade
    @State private var showPropertiesSheet: Bool = false
    
    // Sheet de Configurações da Mesa
    @State private var showSettingsSheet: Bool = false
    
    // Modal de Mesa Remota P2P & QR Code
    @State private var showMultiplayerHostModal: Bool = false
    @State private var multipeerService = MultipeerGameService.shared
    
    /// Indica se a interface deve utilizar a visualização ampla de 2 colunas para iPad.
    private var isPadLayout: Bool {
        horizontalSizeClass == .regular
    }
    
    // Jogadores ordenados por maior saldo (Ranking da mesa)
    private var rankedPlayers: [Player] {
        viewModel.players.sorted { p1, p2 in
            if p1.isBankrupt != p2.isBankrupt {
                return !p1.isBankrupt // Não-falidos primeiro
            }
            return p1.balance > p2.balance
        }
    }
    
    // Jogador ativo em destaque
    private var activePlayer: Player {
        if let id = selectedPlayerId, let found = viewModel.players.first(where: { $0.id == id }) {
            return found
        }
        return viewModel.players.first ?? Player(name: "Jogador", balance: 1500, color: .blue)
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                PlayfulStage.mesa.gradient
                    .ignoresSafeArea()
                
                if isPadLayout {
                    // MARK: - Layout iPad (2 Colunas / Mesa Lúdica)
                    ipadTwoColumnLayout
                } else {
                    // MARK: - Layout iPhone (Fluxo Vertical Lúdico)
                    iphoneSingleColumnLayout
                }
                
                // MARK: - Toast Flutuante de Ação Remota na Mesa Central (iPhone -> iPad)
                if let notif = viewModel.remoteActionNotification {
                    remoteActionNotificationView(notif)
                        .padding(.top, 12)
                        .transition(.asymmetric(
                            insertion: .move(edge: .top).combined(with: .opacity).combined(with: .scale(scale: 0.9)),
                            removal: .move(edge: .top).combined(with: .opacity)
                        ))
                        .zIndex(200)
                }
                
                // MARK: - Toast Flutuante de Ação Desfeita (Undo)
                if let undoMsg = viewModel.undoToastMessage {
                    UndoToastView(message: undoMsg) {
                        withAnimation {
                            viewModel.undoToastMessage = nil
                        }
                    }
                    .padding(.top, 8)
                    .zIndex(100)
                }
            }
            .navigationBarHidden(true)
            // Diálogo de confirmação de reset
            .confirmationDialog(
                "Encerrar Partida",
                isPresented: $viewModel.showResetConfirmation,
                titleVisibility: .visible
            ) {
                Button("Encerrar e Apagar Jogo", role: .destructive) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                        viewModel.resetGame()
                    }
                }
                Button("Continuar Jogando", role: .cancel) {}
            } message: {
                Text("Deseja realmente apagar a partida e todo o extrato da mesa?")
            }
            // Sheet de Transações e Ajustes
            .sheet(item: $activePlayerForTransaction) { player in
                TransactionModalView(viewModel: viewModel, player: player)
            }
            // Sheet de Gestão de Imóveis & Títulos
            .sheet(isPresented: $showPropertiesSheet) {
                PropertyCatalogView(viewModel: viewModel)
            }
            // Sheet de Extrato Geral e Gráficos Swift Charts
            .sheet(isPresented: $showTransactionHistory) {
                TransactionHistoryView(viewModel: viewModel)
            }
            // Sheet de Configurações da Mesa (iPad / iPhone)
            .sheet(isPresented: $showSettingsSheet) {
                tableSettingsSheet
            }
            // Sheet de Mesa Remota P2P & QR Code do Host
            .sheet(isPresented: $showMultiplayerHostModal) {
                MultiplayerHostModalView(viewModel: viewModel)
            }
            .onAppear {
                if selectedPlayerId == nil {
                    selectedPlayerId = viewModel.players.first?.id
                }
                if multipeerService.role != .host {
                    multipeerService.startHosting(gameId: UUID())
                }
            }
        }
    }
    
    // MARK: - Layout iPad Multi-Coluna (Split View com Cartão 3D Hero, Placar Compacto e Caixa Full Height)
    
    private var ipadTwoColumnLayout: some View {
        VStack(spacing: 12) {
            topNavBar.playfulEnter(delay: 0)
            
            HStack(alignment: .top, spacing: 20) {
                // Coluna Esquerda: Cartão 3D Hero + Placar Compacto ao Lado + 4 Moedas + Dados + Extrato Inline
                VStack{
                    VStack(alignment: .center, spacing: 18) {
                        HStack(alignment: .top, spacing: 16) {
                            PlayfulHeroCardView(
                                player: activePlayer,
                                players: viewModel.players,
                                properties: viewModel.properties,
                                onSelectPlayer: { p in
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                        selectedPlayerId = p.id
                                    }
                                },
                                onOpenCardActions: {
                                    selectedPlayerId = activePlayer.id
                                }
                            )
                            
                            CompactLeaderboardWidget(
                                players: viewModel.players,
                                properties: viewModel.properties,
                                selectedPlayerId: selectedPlayerId,
                                onSelectPlayer: { p in
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                        selectedPlayerId = p.id
                                    }
                                }
                            )
                        }
                        .padding(.horizontal, 4)
                        .playfulEnter(delay: 0.06)
                        
                        primaryActionConsole
                            .padding(.horizontal, 6)
                            .playfulEnter(delay: 0.12)
                        
                        if viewModel.isDiceEnabled {
                            DiceRollerView(viewModel: viewModel)
                                .transition(.asymmetric(
                                    insertion: .scale(scale: 0.96).combined(with: .opacity).combined(with: .move(edge: .top)),
                                    removal: .scale(scale: 0.96).combined(with: .opacity)
                                ))
                                .padding(.horizontal, 4)
                        }
                        
                        InlineStatementCardView(
                            viewModel: viewModel,
                            onOpenFullCharts: {
                                showTransactionHistory = true
                            }
                        )
                        .padding(.horizontal, 4)
                    }
                    .padding(.bottom, 16)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                
                // Coluna Direita: Caixa / Painel Integrado de Operações ocupando todo o height
                IntegratedOperationPanel(
                    viewModel: viewModel,
                    selectedPlayerId: $selectedPlayerId
                )
                .frame(width: 370)
                .frame(maxHeight: .infinity)
            }
            .frame(maxHeight: .infinity)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .frame(maxHeight: .infinity)
    }
    
    // MARK: - Layout iPhone (Coluna Única Lúdica)
    
    private var iphoneSingleColumnLayout: some View {
        ScrollView {
            VStack(alignment: .center, spacing: 20) {
                topNavBar
                
                PlayfulHeroCardView(
                    player: activePlayer,
                    players: viewModel.players,
                    properties: viewModel.properties,
                    onSelectPlayer: { p in
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                            selectedPlayerId = p.id
                        }
                    },
                    onOpenCardActions: {
                        activePlayerForTransaction = activePlayer
                    }
                )
                
                primaryActionConsole
                
                if viewModel.isDiceEnabled {
                    DiceRollerView(viewModel: viewModel)
                        .padding(.horizontal, 4)
                        .transition(.asymmetric(
                            insertion: .scale(scale: 0.96).combined(with: .opacity).combined(with: .move(edge: .top)),
                            removal: .scale(scale: 0.96).combined(with: .opacity)
                        ))
                }
                
                InlineStatementCardView(
                    viewModel: viewModel,
                    onOpenFullCharts: {
                        showTransactionHistory = true
                    }
                )
                
                tableLeaderboardSection
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
    }
    
    // MARK: - Subviews de Componentes
    
    /// Top Bar com status, cronômetro de partida, botão Desfazer, Dados, Extrato, Som, Configurações e Pausar
    private var topNavBar: some View {
        Group {
            if isPadLayout {
                GeometryReader { geo in
                    ScrollView(.horizontal, showsIndicators: false) {
                        topNavBarContent
                            .frame(minWidth: geo.size.width)
                    }
                }
                .frame(height: 44)
            } else {
                topNavBarContent
            }
        }
        .padding(.top, 2)
    }
    
    private var topNavBarContent: some View {
        HStack(alignment: .center, spacing: isPadLayout ? 8 : 4) {
            VStack(alignment: .leading, spacing: 1) {
                Text("BANCO DIGITAL")
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundStyle(PlayfulPalette.ink)
                    .tracking(1)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                HStack(spacing: 5) {
                    Circle()
                        .fill(PlayfulPalette.emerald)
                        .frame(width: 7, height: 7)
                        .overlay(
                            Circle().strokeBorder(Color.white, lineWidth: 1.2)
                        )
                    
                    Text("\(viewModel.activePlayers.count) amigos")
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .foregroundStyle(PlayfulPalette.ink.opacity(0.85))
                        .lineLimit(1)
                }
            }
            
            Spacer(minLength: 4)
            
            // Pílula do Cronômetro ao Vivo
            HStack(spacing: 4) {
                Image(systemName: "stopwatch.fill")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(PlayfulPalette.cobaltText)
                
                Text(viewModel.formattedElapsedTime)
                    .font(.system(size: 11.5, weight: .black, design: .monospaced))
                    .foregroundStyle(PlayfulPalette.ink)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .playful3DSurface(.white, cornerRadius: 999, depth: 2.5)
            
            // Botão Desfazer (Undo)
            Button {
                SoundManager.play(.buttonTap)
                HapticManager.impact(.medium)
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    viewModel.undoLastTransaction()
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 11, weight: .black))
                    if isPadLayout {
                        Text("Desfazer")
                            .font(.caption.weight(.black))
                    }
                }
                .foregroundStyle(viewModel.canUndo ? PlayfulPalette.inkDeep : PlayfulPalette.ink)
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
            }
            .buttonStyle(Playful3DButtonStyle(kind: viewModel.canUndo ? .gold : .white, cornerRadius: 999, depth: 2.5))
            .disabled(!viewModel.canUndo)
            .opacity(viewModel.canUndo ? 1 : 0.55)
            .accessibilityLabel("Desfazer última jogada")
            .keyboardShortcut("z", modifiers: .command)
            
            // Botão Mesa P2P / QR Code (iPad e iPhone)
            Button {
                showMultiplayerHostModal = true
                SoundManager.play(.buttonTap)
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "qrcode.viewfinder")
                        .font(.system(size: 11, weight: .black))
                        .foregroundStyle(multipeerService.connectedDevices.isEmpty ? PlayfulPalette.inkDeep : PlayfulPalette.yellowAccent)
                    if isPadLayout {
                        Text("PIN: \(multipeerService.currentSessionId)")
                            .font(.system(size: 11, weight: .black, design: .monospaced))
                        if !multipeerService.connectedDevices.isEmpty {
                            Text("(\(multipeerService.connectedDevices.count) 📱)")
                                .font(.caption2.weight(.heavy))
                        }
                    } else {
                        Text(multipeerService.currentSessionId)
                            .font(.system(size: 10, weight: .black, design: .monospaced))
                    }
                }
                .foregroundStyle(multipeerService.connectedDevices.isEmpty ? PlayfulPalette.inkDeep : .white)
                .padding(.horizontal, isPadLayout ? 10 : 8)
                .padding(.vertical, 6)
            }
            .buttonStyle(Playful3DButtonStyle(
                kind: multipeerService.connectedDevices.isEmpty ? .gold : .emerald,
                cornerRadius: 999,
                depth: 2.5
            ))
            
            // Controles Exclusivos de Mesa Ampla (iPad)
            if isPadLayout {
                // Botão Dados Virtuais
                Button {
                    SoundManager.play(.buttonTap)
                    HapticManager.impact(.medium)
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        viewModel.isDiceEnabled.toggle()
                        if viewModel.isDiceEnabled {
                            viewModel.rollDice()
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "die.face.5.fill")
                            .font(.system(size: 12, weight: .black))
                        Text("Dados")
                            .font(.caption.weight(.black))
                    }
                    .foregroundStyle(PlayfulPalette.inkDeep)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                }
                .buttonStyle(Playful3DButtonStyle(kind: viewModel.isDiceEnabled ? .yellow : .white, cornerRadius: 999, depth: 2.5))
                
                // Botão Imóveis & Títulos
                Button {
                    showPropertiesSheet = true
                    SoundManager.play(.buttonTap)
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "building.2.fill")
                            .font(.system(size: 11, weight: .black))
                            .foregroundStyle(PlayfulPalette.cobaltText)
                        Text("Imóveis")
                            .font(.caption.weight(.black))
                            .foregroundStyle(PlayfulPalette.ink)
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 999, depth: 2.5))
                
                // Botão Gráficos & Extrato
                Button {
                    showTransactionHistory = true
                    SoundManager.play(.buttonTap)
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 11, weight: .black))
                            .foregroundStyle(PlayfulPalette.cobaltText)
                        Text("Extrato")
                            .font(.caption.weight(.black))
                            .foregroundStyle(PlayfulPalette.ink)
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 999, depth: 2.5))
                
                // Botão de Áudio (Mudo / Som)
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        viewModel.isSoundEnabled.toggle()
                        if viewModel.isSoundEnabled {
                            SoundManager.play(.buttonTap)
                        }
                    }
                } label: {
                    Image(systemName: viewModel.isSoundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(PlayfulPalette.ink)
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 15, depth: 2.5))
                
                // Botão de Opções / Configurações da Mesa
                Button {
                    showSettingsSheet = true
                    SoundManager.play(.buttonTap)
                } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(PlayfulPalette.ink)
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 15, depth: 2.5))
            } else {
                // Botão de Opções / Configurações da Mesa (iPhone)
                Button {
                    showSettingsSheet = true
                    SoundManager.play(.buttonTap)
                } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(PlayfulPalette.ink)
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 15, depth: 2.5))
                .accessibilityLabel("Configurações da mesa")
            }
            
            // Botão "Pausar & Salvar" (iPad e iPhone)
            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    viewModel.pauseGame()
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "pause.fill")
                        .font(.system(size: 9, weight: .black))
                    if isPadLayout {
                        Text("Pausar")
                            .font(.system(size: 11.5, weight: .black, design: .rounded))
                    }
                }
                .foregroundStyle(PlayfulPalette.ink)
                .padding(.horizontal, isPadLayout ? 10 : 0)
                .padding(.vertical, isPadLayout ? 6 : 0)
                .frame(width: isPadLayout ? nil : 30, height: isPadLayout ? nil : 30)
            }
            .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: isPadLayout ? 999 : 15, depth: 2.5))
            .accessibilityLabel("Pausar e salvar partida")
        }
    }
    
    /// Console Primário de Ações do Jogador Ativo (2 Principais + 2 Secundários)
    private var primaryActionConsole: some View {
        VStack(spacing: 10) {
            // Linha Principal: Salário (+2.000) & Pagar / Transferir
            HStack(spacing: 12) {
                // 1. 🟢 Salário +2.000 ao passar pelo Início
                Button {
                    SoundManager.play(.buttonTap)
                    HapticManager.impact(.medium)
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                        viewModel.receiveSalary(for: activePlayer.id)
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 20, weight: .black))
                            .foregroundStyle(PlayfulPalette.yellowAccent)
                        
                        VStack(alignment: .leading, spacing: 0) {
                            Text("+2.000")
                                .font(.system(size: 16, weight: .black, design: .rounded))
                            Text("Ponto de Partida")
                                .font(.system(size: 10.5, weight: .bold, design: .rounded))
                                .opacity(0.85)
                        }
                        .foregroundStyle(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .emerald, cornerRadius: 22, depth: 4.5))
                
                // 2. 🔴 Pagar / Transferir para Amigo ou Banco
                Button {
                    SoundManager.play(.buttonTap)
                    HapticManager.impact(.medium)
                    activePlayerForTransaction = activePlayer
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "dollarsign.arrow.circlepath")
                            .font(.system(size: 20, weight: .black))
                            .foregroundStyle(PlayfulPalette.yellowAccent)
                        
                        VStack(alignment: .leading, spacing: 0) {
                            Text("Pagar")
                                .font(.system(size: 16, weight: .black, design: .rounded))
                            Text("Transferir / Taxa")
                                .font(.system(size: 10.5, weight: .bold, design: .rounded))
                                .opacity(0.85)
                        }
                        .foregroundStyle(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .crimson, cornerRadius: 22, depth: 4.5))
            }
            
            // Linha Secundária: Imóveis & Dados Virtuais
            HStack(spacing: 10) {
                // 3. 🏢 Imóveis & Títulos de Propriedade
                Button {
                    SoundManager.play(.buttonTap)
                    HapticManager.impact(.medium)
                    showPropertiesSheet = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "building.2.fill")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(PlayfulPalette.cobaltText)
                        Text("Imóveis & Cartas")
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundStyle(PlayfulPalette.ink)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 38)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .white, cornerRadius: 18, depth: 3))
                
                // 4. 🎲 Dados Virtuais (Lança ou Ativa)
                Button {
                    SoundManager.play(.buttonTap)
                    HapticManager.impact(.medium)
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                        if !viewModel.isDiceEnabled {
                            viewModel.isDiceEnabled = true
                        }
                        viewModel.rollDice()
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "die.face.5.fill")
                            .font(.system(size: 14, weight: .bold))
                        Text(viewModel.isDiceEnabled ? "Rolar Dados" : "Ativar Dados")
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                    }
                    .foregroundStyle(PlayfulPalette.inkDeep)
                    .frame(maxWidth: .infinity)
                    .frame(height: 38)
                }
                .buttonStyle(Playful3DButtonStyle(kind: .yellow, cornerRadius: 18, depth: 3))
            }
        }
        .padding(.horizontal, 2)
    }
    
    /// Lista de Todos os Jogadores na Mesa (iPhone)
    private var tableLeaderboardSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Mesa de Amigos (Saldos)")
                    .font(.headline.weight(.heavy))
                    .foregroundStyle(PlayfulPalette.ink)
                
                Spacer()
                
                Text("Total: \(viewModel.totalMoneyInCirculation.asCurrency)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(PlayfulPalette.slateText)
            }
            
            LazyVStack(spacing: 10) {
                ForEach(Array(rankedPlayers.enumerated()), id: \.element.id) { index, player in
                    let isSelected = activePlayer.id == player.id
                    PlayerDashboardCard(
                        player: player,
                        properties: viewModel.properties,
                        rank: index + 1,
                        isSelected: isSelected,
                        onSelect: {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                selectedPlayerId = player.id
                                HapticManager.impact(.light)
                            }
                        },
                        onQuickAddSalary: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                                viewModel.receiveSalary(for: player.id)
                            }
                        },
                        onOpenActions: {
                            activePlayerForTransaction = player
                        },
                        onToggleBankruptcy: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                                viewModel.toggleBankruptcy(for: player.id)
                            }
                        }
                    )
                }
            }
        }
    }
    
    // MARK: - Sheet de Configurações da Mesa
    
    private var tableSettingsSheet: some View {
        NavigationStack {
            ZStack {
                PlayfulStage.mesa.gradient
                    .ignoresSafeArea()
                
                List {
                    Section("Estatísticas da Partida") {
                        HStack {
                            Label("Tempo de Partida", systemImage: "stopwatch.fill")
                            Spacer()
                            Text(viewModel.formattedElapsedTime)
                                .font(.headline.weight(.heavy))
                                .foregroundStyle(PlayfulPalette.cobaltText)
                        }
                        
                        HStack {
                            Label("Total em Circulação", systemImage: "banknote.fill")
                            Spacer()
                            Text(viewModel.totalMoneyInCirculation.asCurrency)
                                .font(.subheadline.weight(.bold))
                        }
                    }
                    
                    Section("Recursos de Jogo no iPad") {
                        Toggle(isOn: $viewModel.isDiceEnabled) {
                            Label("Dados Virtuais (Dice Roller)", systemImage: "die.face.5.fill")
                        }
                        
                        Toggle(isOn: $viewModel.isSoundEnabled) {
                            Label("Efeitos Sonoros (Audio FX)", systemImage: "speaker.wave.2.fill")
                        }
                        
                        Toggle(isOn: $viewModel.isKeepScreenAwakeEnabled) {
                            Label("Manter Tela Sempre Ativa", systemImage: "sun.max.fill")
                        }
                    }
                    
                    Section("Ações da Partida") {
                        if viewModel.canUndo {
                            Button {
                                showSettingsSheet = false
                                viewModel.undoLastTransaction()
                            } label: {
                                Label("Desfazer Última Movimentação (⌘Z)", systemImage: "arrow.uturn.backward")
                                    .foregroundStyle(PlayfulPalette.ink)
                            }
                        }
                        
                        Button(role: .destructive) {
                            showSettingsSheet = false
                            viewModel.showResetConfirmation = true
                        } label: {
                            Label("Encerrar e Apagar Partida", systemImage: "trash.fill")
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Configurações da Mesa")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fechar") {
                        showSettingsSheet = false
                    }
                    .font(.headline.weight(.bold))
                    .foregroundStyle(PlayfulPalette.ink)
                }
            }
        }
        .presentationDetents([.medium])
    }
    
    // MARK: - Toast Flutuante de Ação Remota (Stitch)
    
    private func remoteActionNotificationView(_ notif: ActionNotification) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(notificationColor(notif.colorName))
                    .frame(width: 38, height: 38)
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.6), lineWidth: 1.5))
                Image(systemName: notif.icon)
                    .font(.system(size: 16, weight: .black))
                    .foregroundStyle(notif.colorName == "yellow" ? PlayfulPalette.inkDeep : .white)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(notif.title)
                    .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                    .foregroundStyle(PlayfulPalette.ink)
                Text(notif.subtitle)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(PlayfulPalette.slateText)
                    .lineLimit(2)
            }
            
            Spacer(minLength: 4)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: 420)
        .playful3DSurface(.white, cornerRadius: 22, depth: 4)
    }
    
    private func notificationColor(_ name: String) -> Color {
        switch name {
        case "green": return PlayfulPalette.emerald
        case "coral": return PlayfulPalette.crimson
        case "yellow": return PlayfulPalette.gold
        case "blue", "purple": return PlayfulPalette.cobalt
        default: return PlayfulPalette.gold
        }
    }
}

#Preview {
    let vm = GameViewModel()
    vm.players = [
        Player(name: "Kauã Vinícius", balance: 3200, color: .blue),
        Player(name: "Mariana Souza", balance: 2100, color: .purple),
        Player(name: "Lucas Lima", balance: 950, color: .orange)
    ]
    vm.isGameActive = true
    return GameDashboardView(viewModel: vm)
}
