//
//  CharacterStatusPanel.swift
//  RPGv2
//

import SwiftUI

struct CharacterStatusPanel: View {

    // MARK: - Properties
    let characterName: String
    let maxHealth: Int
    let currentHealth: Int
    let statusEffects: [any StatusEffect]
    let showHPNumbers: Bool

    // MARK: - Init
    init(
        characterName: String,
        maxHealth: Int,
        currentHealth: Int,
        statusEffects: [any StatusEffect] = [],
        showHPNumbers: Bool = false
    ) {
        self.characterName = characterName
        self.maxHealth = maxHealth
        self.currentHealth = max(0, min(currentHealth, maxHealth))
        self.statusEffects = statusEffects
        self.showHPNumbers = showHPNumbers
    }

    // MARK: - Computed
    private var healthPercentage: CGFloat {
        guard maxHealth > 0 else { return 0 }
        return CGFloat(currentHealth) / CGFloat(maxHealth)
    }

    private var barColor: Color {
        switch healthPercentage {
        case 0.5...1.0: return Color(red: 0.18, green: 0.80, blue: 0.22)
        case 0.25..<0.5: return Color(red: 0.95, green: 0.75, blue: 0.10)
        default:        return Color(red: 0.90, green: 0.18, blue: 0.18)
        }
    }

    // MARK: - Body
    var body: some View {
        VStack {
            VStack(alignment: .leading, spacing: 4) {
                // Nome do personagem
                Text(characterName.uppercased())
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(.black)
                
                // Linha "HP" label + barra
                HStack(spacing: 6) {
                    Text("HP")
                        .font(.system(size: 11, weight: .heavy, design: .monospaced))
                        .foregroundColor(Color(red: 0.85, green: 0.60, blue: 0.0))
                    
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color(red: 0.35, green: 0.35, blue: 0.35))
                                .frame(height: 10)
                            
                            RoundedRectangle(cornerRadius: 2)
                                .fill(barColor)
                                .frame(width: geo.size.width * healthPercentage, height: 10)
                                .animation(.easeInOut(duration: 0.2), value: healthPercentage)
                        }
                    }
                    .frame(height: 10)
                }
                
                // Números de HP (só no painel do player)
                if showHPNumbers {
                    HStack {
                        Spacer()
                        Text("\(currentHealth) / \(maxHealth)")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(.black)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(PixelBorderBox())
            
            // Ícones de status effect
            HStack(spacing: 4) {
                ForEach(statusEffectsFlattened, id: \.id) { item in
                    Image(item.textureName)
                        .resizable()
                        .frame(width: 18, height: 18)
                }
                Spacer()
            }
            .frame(height: 20)
            .opacity(statusEffectsFlattened.isEmpty ? 0 : 1)
            
            
        }
        .frame(width: 190)
    }

    // MARK: - Helpers

    private var statusEffectsFlattened: [StatusEffectItem] {
        var items: [StatusEffectItem] = []
        for effect in statusEffects {
            for i in 0..<effect.remainingTurns {
                items.append(StatusEffectItem(
                    id: "\(effect.textureName)-\(i)",
                    textureName: effect.textureName
                ))
            }
        }
        return items
    }
}

// MARK: - Helper types

private struct StatusEffectItem: Identifiable {
    let id: String
    let textureName: String
}

// MARK: - Preview

#Preview {
    ZStack {
        Color(red: 0.4, green: 0.6, blue: 0.3).ignoresSafeArea()
        VStack(spacing: 20) {
            CharacterStatusPanel(
                characterName: "Enderman",
                maxHealth: 50,
                currentHealth: 40,
                showHPNumbers: false
            )
            CharacterStatusPanel(
                characterName: "Steve",
                maxHealth: 72,
                currentHealth: 72,
                statusEffects: [Teleport(turns: 3,
                                         percentage: 10)],
                showHPNumbers: true
            )
        }
    }
}
