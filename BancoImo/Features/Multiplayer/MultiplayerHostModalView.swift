//
//  MultiplayerHostModalView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI
import MultipeerConnectivity

/// Modal exibido no iPad (Mesa Central) para gerenciamento da transmissão local P2P e pareamento por QR Code.
struct MultiplayerHostModalView: View {
    @Bindable var viewModel: GameViewModel
    @State private var multipeerService = MultipeerGameService.shared
    @Environment(\.dismiss) private var dismiss
    
    private var qrCodePayloadString: String {
        let qrData = HostQRData(
            sessionId: multipeerService.currentSessionId,
            hostName: multipeerService.myPeerID.displayName,
            gameId: UUID(),
            serviceType: MultipeerGameService.serviceType
        )
        return qrData.encodeToString() ?? multipeerService.currentSessionId
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                PlayfulStage.social.gradient
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // MARK: 1. Cabeçalho Pôster e QR Code 3D
                        VStack(spacing: 14) {
                            PlayfulPosterTitle(text: "MESA P2P", size: 36, ink: PlayfulPalette.ink)
                            
                            Text("Compartilhe o QR Code para os iPhones entrarem na sua mesa")
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundStyle(PlayfulPalette.slateText)
                                .multilineTextAlignment(.center)
                            
                            QRCodeGeneratorView(
                                qrDataString: qrCodePayloadString,
                                sessionPin: multipeerService.currentSessionId,
                                hostName: multipeerService.myPeerID.displayName
                            )
                        }
                        .padding(.top, 8)
                        
                        // MARK: 2. Instruções Rápidas para os Amigos
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(PlayfulPalette.gold)
                                Image(systemName: "iphone.gen3")
                                    .font(.system(size: 15, weight: .black))
                                    .foregroundStyle(PlayfulPalette.inkDeep)
                            }
                            .frame(width: 38, height: 38)
                            .overlay(Circle().stroke(Color.white, lineWidth: 2.5))
                            .playful3DSurface(.white, cornerRadius: 19, depth: 3)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Como os amigos conectam?")
                                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                                    .foregroundStyle(PlayfulPalette.ink)
                                Text("Basta abrir o Banco Imobiliário no iPhone e tocar em \"Entrar por QR Code\".")
                                    .font(.system(size: 11.5, weight: .medium))
                                    .foregroundStyle(PlayfulPalette.slateText)
                            }
                            
                            Spacer()
                        }
                        .padding(14)
                        .playful3DSurface(.white, cornerRadius: 20, depth: 3.5)
                        .padding(.horizontal, 20)
                        
                        // MARK: 3. Dispositivos e Carteiras Conectadas
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(PlayfulPalette.emerald)
                                        .frame(width: 8, height: 8)
                                        .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                                    
                                    Text("DISPOSITIVOS CONECTADOS (\(multipeerService.connectedDevices.count))")
                                        .font(.system(size: 11, weight: .black, design: .rounded))
                                        .foregroundStyle(PlayfulPalette.ink)
                                        .tracking(0.8)
                                }
                                
                                Spacer()
                            }
                            
                            if multipeerService.connectedDevices.isEmpty {
                                HStack {
                                    Spacer()
                                    VStack(spacing: 6) {
                                        Image(systemName: "antenna.radiowaves.left.and.right")
                                            .font(.system(size: 24))
                                            .foregroundStyle(PlayfulPalette.cobaltText)
                                        Text("Aguardando conexões dos iPhones...")
                                            .font(.system(size: 12, weight: .bold, design: .rounded))
                                            .foregroundStyle(PlayfulPalette.slateText)
                                    }
                                    .padding(.vertical, 20)
                                    Spacer()
                                }
                                .playful3DSurface(.white, cornerRadius: 20, depth: 3)
                            } else {
                                VStack(spacing: 8) {
                                    ForEach(multipeerService.connectedDevices) { device in
                                        connectedDeviceRow(device)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Mesa Remota P2P")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Concluído") {
                        dismiss()
                    }
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(PlayfulPalette.ink)
                }
            }
            .onAppear {
                if multipeerService.role != .host {
                    multipeerService.startHosting(gameId: UUID())
                }
            }
        }
    }
    
    private func connectedDeviceRow(_ device: ConnectedPeerDevice) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(PlayfulPalette.emerald)
                Image(systemName: "iphone")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
            }
            .frame(width: 36, height: 36)
            .overlay(Circle().stroke(Color.white, lineWidth: 2))
            .playful3DSurface(.white, cornerRadius: 18, depth: 2.5)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(device.deviceDisplayName)
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundStyle(PlayfulPalette.ink)
                
                if let claimedId = device.claimedPlayerId,
                   let player = viewModel.players.first(where: { $0.id == claimedId }) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(player.color.color)
                            .frame(width: 8, height: 8)
                            .overlay(Circle().stroke(PlayfulPalette.slateBorder, lineWidth: 1))
                        Text("Controlando: \(player.name)")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundStyle(PlayfulPalette.slateText)
                    }
                } else {
                    Text("Escolhendo peão...")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(PlayfulPalette.slateText)
                }
            }
            
            Spacer()
            
            Button {
                SoundManager.play(.buttonTap)
                HapticManager.impact(.light)
                multipeerService.disconnectDevice(peerName: device.peerIdName)
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(PlayfulPalette.crimson)
            }
            .accessibilityLabel("Desconectar \(device.deviceDisplayName)")
        }
        .padding(12)
        .playful3DSurface(.white, cornerRadius: 18, depth: 3)
    }
}

#Preview {
    MultiplayerHostModalView(viewModel: GameViewModel())
}
