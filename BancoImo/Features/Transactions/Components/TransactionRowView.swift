//
//  TransactionRowView.swift
//  BancoImo
//
//  Created by iOS Senior Developer.
//

import SwiftUI

/// Linha de extrato do redesign Stitch: medalhão 3D com ícone semântico e superfície extrudada adaptativa.
struct TransactionRowView: View {
    let transaction: Transaction
    
    var body: some View {
        HStack(spacing: 12) {
            // Medalhão 3D com ícone semântico
            ZStack {
                Circle()
                    .fill(PlayfulPalette.darkSurface)
                Image(systemName: transaction.type.iconName)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(iconColor)
            }
            .frame(width: 40, height: 40)
            .overlay(Circle().stroke(Color.white, lineWidth: 2.5))
            .playful3DSurface(.white, cornerRadius: 20, depth: 3)
            
            // Descrição da Transação
            VStack(alignment: .leading, spacing: 3) {
                Text(transaction.title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(PlayfulPalette.ink)
                    .lineLimit(2)
                
                Text(transaction.subtitle)
                    .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                    .foregroundStyle(PlayfulPalette.slateText)
                    .lineLimit(2)
            }
            
            Spacer(minLength: 4)
            
            // Valor e Hora
            VStack(alignment: .trailing, spacing: 3) {
                if transaction.type != .bankruptcy {
                    Text(amountPrefix + transaction.amount.asCurrency)
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundStyle(amountColor)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                
                Text(transaction.formattedTime)
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(PlayfulPalette.slateText.opacity(0.85))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .playful3DSurface(.white, cornerRadius: 20, depth: 3.5)
    }
    
    // MARK: - Helpers Visuais
    
    private var iconColor: Color {
        switch transaction.type {
        case .salary, .bankDeposit, .propertyMortgage, .houseSell:
            return PlayfulPalette.limeAccent
        case .bankPayment, .houseBuild, .propertyUnmortgage:
            return PlayfulPalette.adaptive(light: PlayfulPalette.crimson,
                                           dark: Color(red: 1.0, green: 0.46, blue: 0.50))
        case .propertyPurchase, .propertySale:
            return PlayfulPalette.gold
        case .transfer, .rentPayment:
            return PlayfulPalette.adaptive(light: Color(red: 0.45, green: 0.72, blue: 1.0),
                                           dark: PlayfulPalette.cobaltText)
        case .initialBalance:
            return PlayfulPalette.yellowAccent
        case .bankruptcy:
            return PlayfulPalette.amberAccent
        }
    }
    
    private var amountColor: Color {
        switch transaction.type {
        case .salary, .bankDeposit, .propertyMortgage, .houseSell:
            return PlayfulPalette.adaptive(light: PlayfulPalette.emerald,
                                           dark: PlayfulPalette.limeAccent)
        case .bankPayment, .houseBuild, .propertyUnmortgage, .propertyPurchase:
            return PlayfulPalette.adaptive(light: PlayfulPalette.crimson,
                                           dark: Color(red: 1.0, green: 0.46, blue: 0.50))
        case .transfer, .propertySale, .rentPayment:
            return PlayfulPalette.ink
        case .initialBalance:
            return PlayfulPalette.slateText
        case .bankruptcy:
            return PlayfulPalette.slateText
        }
    }
    
    private var amountPrefix: String {
        switch transaction.type {
        case .salary, .bankDeposit, .propertyMortgage, .houseSell:
            return "+"
        case .bankPayment, .houseBuild, .propertyUnmortgage, .propertyPurchase:
            return "-"
        case .transfer, .propertySale, .rentPayment, .initialBalance, .bankruptcy:
            return ""
        }
    }
}

#Preview {
    ZStack {
        PlayfulStage.transactions.gradient.ignoresSafeArea()
        VStack(spacing: 10) {
            TransactionRowView(
                transaction: Transaction(
                    type: .salary,
                    amount: 200,
                    receiverName: "Kauã",
                    title: "Passou pelo Início (+200)",
                    subtitle: "Kauã recebeu o salário da rodada do Banco"
                )
            )
            TransactionRowView(
                transaction: Transaction(
                    type: .transfer,
                    amount: 150,
                    senderName: "Mariana",
                    receiverName: "Kauã",
                    title: "Aluguel / Pagamento",
                    subtitle: "Mariana pagou R$ 150 para Kauã"
                )
            )
        }
        .padding()
    }
}
