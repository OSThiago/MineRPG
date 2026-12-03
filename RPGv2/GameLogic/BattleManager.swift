//
//  BattleManager.swift
//  RPGMinecraft
//
//  Created by Thiago de Oliveira Sousa on 31/12/25.
//

import SwiftUI
import Combine

protocol BattleManagerProtocol {
    func battleDidEnd()
}

@MainActor
final class BattleManager: ObservableObject {
    
    var battleProtocol: BattleManagerProtocol?
    
    let player: Player
    let enemy: Player

    // Publicados para a UI reagir
    @Published var playerHealth: Int
    @Published var enemyHealth: Int
    @Published var playerStatusEffects: [any StatusEffect] = []
    @Published var enemyStatusEffects: [any StatusEffect] = []
    @Published var isPlayerTurn = true
    @Published var dialogText: String = ""

    @Published var dialogAction: ((String) async -> Void)?
    @Published var animationAction: ((Attack, Bool) async -> Void)?  // (attack, isPlayer)
    
    init(player: Player, enemy: Player) {
        self.player = player
        self.enemy = enemy
        self.playerHealth = player.health
        self.enemyHealth = enemy.health
    }

    // Sincroniza os @Published com o estado real dos Players
    private func syncState() {
        playerHealth = player.health
        enemyHealth = enemy.health
        playerStatusEffects = player.statusEffects
        enemyStatusEffects = enemy.statusEffects
    }

    func playerAttack(attackIndex: Int) {
        Task {
            let attack = player.character.attacks[attackIndex]

            player.character.attackPlayer(
                player: player,
                enemy: enemy,
                with: attack
            )

            attack.decraseAttacksRemaining(quantity: 1)

            await animationAction?(attack, true)
            syncState()

            logDebug("quantidade de ataques do \(attack.name): \(attack.remainingAttacks)")

            isPlayerTurn = false

            await dialogAction?(attack.attackDiolog)
            await sleep(seconds: 1.5)
            attack.setAttackdialog("")

            if checkIsEnd() {
                await endGame()
                return
            }

            startEnemyTurn()
        }
    }

    func startEnemyTurn() {
        Task {
            await self.enemy.processStatusEffects()
            syncState()

            if checkIsEnd() {
                await endGame()
                return
            }

            await sleep(seconds: 0.5)

            var attack = enemy.character.attacks.randomElement()!

            while attack.remainingAttacks <= 0 && enemy.hasAttack() {
                logDebug("trocando de ataque pois o selecionado não está habilitado")
                attack = enemy.character.attacks.randomElement()!
            }

            await self.dialogAction?("\(self.enemy.character.name) usou \(attack.name)")

            self.enemy.character.attackPlayer(
                player: self.enemy,
                enemy: self.player,
                with: attack
            )

            attack.decraseAttacksRemaining(quantity: 1)

            await animationAction?(attack, false)
            syncState()

            logDebug("quantidade de ataques do \(attack.name): \(attack.remainingAttacks)")

            if checkIsEnd() {
                await endGame()
                return
            }

            await sleep(seconds: 1)
            startPlayerTurn()
        }
    }

    func startPlayerTurn() {
        Task {
            await self.player.processStatusEffects()
            syncState()

            if checkIsEnd() {
                await endGame()
                return
            }

            self.isPlayerTurn = true
            await dialogAction?("O que \(player.character.name) vai fazer?")
        }
    }

    func sleep(seconds: TimeInterval) async {
        try? await Task.sleep(
            nanoseconds: UInt64(seconds * 1_000_000_000)
        )
    }
}

// Resetar o game
extension BattleManager {
    func checkIsEnd() -> Bool {
        return player.health <= 0 || enemy.health <= 0
    }

    func endGame() async {
        await sleep(seconds: 1.5)

        isPlayerTurn = false

        if player.health <= 0 {
            print("Inimigo ganhou")
            await dialogAction?("\(enemy.character.name) ganhou!!")
        }

        if enemy.health <= 0 {
            print("Player ganhou")
            await dialogAction?("\(player.character.name) ganhou!!")
        }

        await sleep(seconds: 2)
        player.reset()
        enemy.reset()
        syncState()

        if let battleProtocol {
            battleProtocol.battleDidEnd()
        }
    }
}
