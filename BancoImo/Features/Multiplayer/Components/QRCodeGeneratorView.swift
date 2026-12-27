//
//  QRCodeGeneratorView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI
import CoreImage.CIFilterBuiltins

/// Componente visual para renderização do QR Code de pareamento da mesa com superfície 3D tátil.
struct QRCodeGeneratorView: View {
    let qrDataString: String
    let sessionPin: String
    let hostName: String
    
    @State private var qrImage: UIImage? = nil
    @State private var didCopyPin: Bool = false
    
    private let context = CIContext()
    private let filter = CIFilter.qrCodeGenerator()
    
    var body: some View {
        VStack(spacing: 14) {
            // Cartão 3D do QR Code e PIN
            VStack(spacing: 14) {
                HStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(PlayfulPalette.gold)
                        Image(systemName: "qrcode")
                            .font(.system(size: 14, weight: .black))
                            .foregroundStyle(PlayfulPalette.inkDeep)
                    }
                    .frame(width: 30, height: 30)
                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
                    
                    Text("PAREAMENTO DA MESA")
                        .font(.system(size: 11, weight: .black, design: .rounded))
                        .foregroundStyle(PlayfulPalette.ink)
                        .tracking(0.8)
                    
                    Spacer()
                }
                
                // O QR Code mantém fundo branco puro para leitura confiável pela câmera.
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.white)
                    if let image = qrImage {
                        Image(uiImage: image)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 200, height: 200)
                            .padding(12)
                    } else {
                        ProgressView()
                            .tint(PlayfulPalette.cobalt)
                            .frame(width: 200, height: 200)
                    }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(PlayfulPalette.slateBorder, lineWidth: 1)
                )
                
                // PIN da Mesa para Digitação Rápida ou Backup
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("CÓDIGO DA SALA")
                            .font(.system(size: 9.5, weight: .black, design: .rounded))
                            .foregroundStyle(PlayfulPalette.slateText)
                            .tracking(1)
                        
                        Text(sessionPin)
                            .font(.system(size: 20, weight: .heavy, design: .monospaced))
                            .foregroundStyle(PlayfulPalette.ink)
                    }
                    
                    Spacer()
                    
                    Button {
                        UIPasteboard.general.string = sessionPin
                        SoundManager.play(.buttonTap)
                        HapticManager.impact(.light)
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            didCopyPin = true
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            didCopyPin = false
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: didCopyPin ? "checkmark" : "doc.on.doc.fill")
                                .font(.system(size: 11, weight: .black))
                            Text(didCopyPin ? "Copiado!" : "Copiar")
                                .font(.system(size: 11.5, weight: .bold, design: .rounded))
                        }
                        .foregroundStyle(didCopyPin ? Color.white : PlayfulPalette.inkDeep)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(Playful3DButtonStyle(
                        kind: didCopyPin ? .emerald : .gold,
                        cornerRadius: 999,
                        depth: 3
                    ))
                    .accessibilityLabel(didCopyPin ? "PIN copiado" : "Copiar PIN da sala")
                }
                .padding(.horizontal, 10)
            }
            .padding(18)
            .frame(width: 280)
            .playful3DSurface(.white, cornerRadius: 28, depth: 5)
            
            // Subtítulo explicativo
            HStack(spacing: 6) {
                Image(systemName: "camera.viewfinder")
                    .font(.system(size: 13, weight: .bold))
                Text("Aponte a câmera do iPhone para entrar na mesa")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
            }
            .foregroundStyle(PlayfulPalette.slateText)
            .multilineTextAlignment(.center)
        }
        .onAppear {
            generateQRCode()
        }
        .onChange(of: qrDataString) { _, _ in
            generateQRCode()
        }
    }
    
    private func generateQRCode() {
        let data = Data(qrDataString.utf8)
        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel")
        
        guard let outputImage = filter.outputImage else { return }
        
        // Escala a imagem CIImage para resolução nítida
        let transform = CGAffineTransform(scaleX: 10, y: 10)
        let scaledCIImage = outputImage.transformed(by: transform)
        
        if let cgImage = context.createCGImage(scaledCIImage, from: scaledCIImage.extent) {
            self.qrImage = UIImage(cgImage: cgImage)
        }
    }
}

#Preview {
    ZStack {
        PlayfulStage.social.gradient.ignoresSafeArea()
        QRCodeGeneratorView(
            qrDataString: "BANCOIMO-77B9",
            sessionPin: "77B9",
            hostName: "Mesa Central"
        )
    }
}
