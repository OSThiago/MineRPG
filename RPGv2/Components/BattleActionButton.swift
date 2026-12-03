//
//  BattleActionButton.swift
//  RPGv2
//

import SwiftUI

/// Botão de ação da batalha no estilo da referência:
/// fundo cinza-escuro, ícone à esquerda, label centralizado, quantidade de usos no canto.
struct BattleActionButton: View {
    let icon: String
    let label: String
    /// Quantidade de usos restantes. `nil` = sem contador.
    var remaining: Int? = nil
    var isSelected: Bool = false
    var isDisabled: Bool = false
    let action: () -> Void

    private let bgColor     = Color(red: 0.28, green: 0.30, blue: 0.42)
    private let bgSelected  = Color(red: 0.22, green: 0.24, blue: 0.36)
    private let borderDark  = Color(red: 0.15, green: 0.15, blue: 0.25)
    private let borderLight = Color(red: 0.50, green: 0.52, blue: 0.68)

    var body: some View {
        Button(action: action) {
            ZStack {
                // Fundo
                RoundedRectangle(cornerRadius: 6)
                    .fill(isDisabled ? bgColor.opacity(0.5) : (isSelected ? bgSelected : bgColor))

                // Borda externa
                RoundedRectangle(cornerRadius: 6)
                    .stroke(borderDark, lineWidth: 2.5)

                // Borda interna
                RoundedRectangle(cornerRadius: 4)
                    .stroke(borderLight, lineWidth: 1)
                    .padding(2.5)

                HStack(spacing: 6) {
                    // Triângulo de seleção (só no botão selecionado)
                    if isSelected {
                        Image(systemName: "play.fill")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(.white)
                    }

                    // Ícone emoji
                    Text(icon)
                        .font(.system(size: 20))

                    // Label
                    Text(label)
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .foregroundColor(isDisabled ? .gray : .white)

                    Spacer(minLength: 0)

                    // Contador de usos restantes
                    if let remaining = remaining {
                        Text("\(remaining)")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(remaining == 0 ? .red : Color(red: 0.9, green: 0.8, blue: 0.3))
                            .padding(.trailing, 4)
                    }
                }
                .padding(.horizontal, 10)
            }
        }
        .frame(height: 50)
        .disabled(isDisabled)
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color(red: 0.4, green: 0.6, blue: 0.3).ignoresSafeArea()
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                BattleActionButton(icon: "⚔️", label: "Atacar", remaining: 10, isSelected: true, isDisabled: false) {}
                BattleActionButton(icon: "🎒", label: "Itens",  remaining: nil, isSelected: false, isDisabled: true)  {}
            }
            HStack(spacing: 8) {
                BattleActionButton(icon: "🟩", label: "Trocar", remaining: nil, isSelected: false, isDisabled: true)  {}
                BattleActionButton(icon: "🏃", label: "Fugir",  remaining: nil, isSelected: false, isDisabled: false) {}
            }
        }
        .padding(.horizontal, 12)
    }
}
