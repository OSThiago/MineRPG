//
//  Teleport.swift
//  RPGMinecraft
//
//  Created by Thiago de Oliveira Sousa on 22/02/26.
//

import Foundation

class Teleport: StatusEffect {
    var type: StatusEffectType = .teleport
    var remainingTurns: Int
    
    var accuracyPercentage: Int = 0
    
    init(turns: Int, percentage: Int) {
        self.remainingTurns = turns
        self.upPercentage(value: percentage)
    }
    
    func onTurnStart(player: Player) {
        setRemainingTurns(to: remainingTurns - 1)
        downPercentage(value: 10)
    }
    
    func upPercentage(value: Int) {
        let maxPercentage = 80
        var result = accuracyPercentage + value
        if result > maxPercentage {
            result = maxPercentage
        }
        self.accuracyPercentage = result
    }
    
    func downPercentage(value: Int) {
        let minPercentage = 0
        var result = self.accuracyPercentage - value
        if result < minPercentage {
            result = minPercentage
        }
        self.accuracyPercentage = result
    }
    
    func setRemainingTurns(to turns: Int) {
        self.remainingTurns = turns
    }
    
    func calculateDamage(damage: Int) -> Int {
        let maxAccuracy = 80
    
        let chanceAttack = Int.random(in: 0...maxAccuracy)
        
        logDebug("Chache de ataque: \(chanceAttack) | Chance de ataque atual: \(accuracyPercentage)")
        logDebug("Quantidade de turnos com Teleport: \(remainingTurns)")
        if chanceAttack <= accuracyPercentage {
            Task {
                await DialogController.shared.show("Errou o ataque")
            }
            // Caso não erre, dar um dano minimo
            return 1
        }
        
        return damage
    }
}
