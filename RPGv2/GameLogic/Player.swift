//
//  PlayerNode.swift
//  RPGMinecraft
//
//  Created by Thiago de Oliveira Sousa on 27/12/25.
//

import Foundation

enum Role {
    case player
    case enemy
}

class Player {
    var character: Character
    var spriteName: String
    
    var health: Int
    var statusEffects: [StatusEffect] = []
    
    init(character: Character) {
        self.character = character
        self.health = character.health
        self.spriteName = character.sprites.selectSprite
    }
    
    // Ataque
    func decreaseHealth(amount: Int, isEffectProcess: Bool = false) {
        let minHP = 0
        
        var damage = amount
        
        // Calculo só é feito para ataques diretos, decrease não é usado para efeitos
        if !isEffectProcess {
            // Invisibilidade
            if statusEffects.contains(where: { $0.type == .invisibility }) {
                logDebug("Entrou no if de conter accuracy")
                damage = self.applyAccuracy(damage: amount)
                logDebug("Dano original: \(amount) | Dano final: \(damage)")
            }
            
            // Teleporte
            if statusEffects.contains(where: { $0.type == .teleport }) {
                if let teleportEffect = statusEffects.first(where: { $0.type == .teleport }) as? Teleport {
                    damage = teleportEffect.calculateDamage(damage: damage)
                }
            }
        }
        
        let result = health - damage
        if result < minHP {
            health = minHP
            return
        }
        health = result
    }
    
    // Cura
    func increaseHealth(amount: Int) {
        let maxHP = character.health
        let result = health + amount
        if result > maxHP {
            health = maxHP
            return
        }
        health = result
    }
    
    // Efeitos
    func addStatusEffects(effect: StatusEffect) {
        // Se já tiver o efeito, apenas aumenta a quantidade de turnos para o maximo
        if statusEffects.contains(where: { $0.type == effect.type }) {
            if let index = statusEffects.firstIndex(where: { $0.type == effect.type }) {
                statusEffects[index].remainingTurns = effect.remainingTurns
            }
        } else {
            // Adicionar o efeito caso não tenha ainda na lista
            self.statusEffects.append(effect)
        }
    }
    
    func processStatusEffects() async {
        for status in statusEffects {
            status.onTurnStart(player: self)
            await displayStatus(status: status)
//            await sleep(seconds: 0.5)
        }
        
        statusEffects.removeAll { $0.remainingTurns <= 0 }
    }
    
    func hasAttack() -> Bool {
        for attack in character.attacks {
            if attack.remainingAttacks > 0 {
                logDebug("\(character.name) Ainda possui ataques")
                return true
            }
        }
        logDebug("\(character.name) Não possui ataques")
        return false
    }
    
    private func displayStatus(status: StatusEffect) async {
        switch status.type {
        case .poison:
            await DialogController.shared.show("\(character.name) está envenenado!")
            await sleep(seconds: 0.5)
        default:
            break
        }
    }
    
    private func sleep(seconds: TimeInterval) async {
        try? await Task.sleep(
            nanoseconds: UInt64(seconds * 1_000_000_000)
        )
    }
}

// Logica para resetar todo os status do Player
extension Player {
    func reset() {
        statusEffects.removeAll()
        self.health = character.health
        for atack in character.attacks {
            atack.resetAttacksRemaining()
        }
    }
}

// Accuracy
extension Player {
    /// Efeito para diminuir a precisão
    /// - Parameter damage: Dano original
    /// - Returns: Novo Dano com precisão baixa
    func applyAccuracy(damage: Int) -> Int {
        if statusEffects.contains(where: { $0.type == .invisibility }) {
            let effect = statusEffects.first(where: { $0.type == .invisibility })
            guard let accuracy = effect as? Invisibility else { return damage }
            let newDamage = accuracy.calculateDamage(damage: damage)
            return newDamage
        }
        return damage
    }
}
