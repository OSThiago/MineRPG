//
//  BattleView.swift
//  RPGv2
//
//  Created by Thiago de Oliveira Sousa on 06/11/26.
//

import SwiftUI

struct BattleView: View {

    @EnvironmentObject var router: Router

    @StateObject private var battleManager: BattleManager
    @ObservedObject private var dialogController = DialogController.shared
    @EnvironmentObject var gameSession: GameSession

    // Estado de todas as animações de batalha
    @State var animState = BattleAnimationState()

    init(player: Character, enemy: Character) {
        _battleManager = StateObject(wrappedValue: BattleManager(
            player: Player(character: player),
            enemy: Player(character: enemy)
        ))
    }

    // Ícones para os 4 ataques do player (por índice)
    private let attackIcons = ["⚔️", "💥", "✨", "🧪"]

    // Cor de fundo da área de controle (estilo terra/grama Minecraft)
    private let controlBg = Color(red: 0.24, green: 0.38, blue: 0.18)

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {

                // ── Área de batalha com background ───────────────────────────
                ZStack(alignment: .topLeading) {

                    // Background apenas nesta área
                    Image("background")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height * 0.56)
                        .clipped()

                    // Painel do inimigo: esquerda, descido para ficar abaixo da safe area
                    CharacterStatusPanel(
                        characterName: battleManager.enemy.character.name,
                        maxHealth: battleManager.enemy.character.health,
                        currentHealth: battleManager.enemyHealth,
                        statusEffects: battleManager.enemyStatusEffects,
                        showHPNumbers: false
                    )
                    .padding(.top, geo.size.height * 0.10)
                    .padding(.leading, 12)

                    // Sprite do inimigo: direita, posicionado no terço inferior da área de batalha
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Image(battleManager.enemy.spriteName)
                                .resizable()
                                .scaledToFit()
                                .frame(
                                    width: geo.size.width * 0.38,
                                    height: geo.size.width * 0.38
                                )
                                // Animações de ataque e dano
                                .offset(x: animState.enemyOffset)
                                .scaleEffect(animState.enemyScale)
                                .rotationEffect(.degrees(animState.enemyShake))
                                .colorMultiply(animState.enemyHitFlash ? animState.enemyFlashColor : .white)
                                .padding(.trailing, geo.size.width * 0.08)
                                .padding(.bottom, geo.size.height * 0.14)
                        }
                    }

                    // Sprite do player: esquerda, encostado no fundo
                    VStack {
                        Spacer()
                        HStack {
                            Image(battleManager.player.spriteName)
                                .resizable()
                                .scaledToFit()
                                .frame(
                                    width: geo.size.width * 0.55,
                                    height: geo.size.width * 0.55
                                )
                                // Animações de ataque e dano
                                .offset(x: animState.playerOffset)
                                .scaleEffect(animState.playerScale)
                                .rotationEffect(.degrees(animState.playerShake))
                                .colorMultiply(animState.playerHitFlash ? animState.playerFlashColor : .white)
                                .padding(.leading, geo.size.width * 0.02)
                                .padding(.bottom, 0)
                            Spacer()
                        }
                    }

                    // Painel do player: canto inferior direito
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            CharacterStatusPanel(
                                characterName: battleManager.player.character.name,
                                maxHealth: battleManager.player.character.health,
                                currentHealth: battleManager.playerHealth,
                                statusEffects: battleManager.playerStatusEffects,
                                showHPNumbers: true
                            )
                            .padding(.trailing, 12)
                            .padding(.bottom, 10)
                        }
                    }

                    // Flash de tela inteira para habilidades especiais (Enderman, etc.)
                    if animState.screenFlashOpacity > 0 {
                        animState.screenFlashColor
                            .ignoresSafeArea()
                            .opacity(animState.screenFlashOpacity)
                            .allowsHitTesting(false)
                    }
                }
                .frame(height: geo.size.height * 0.56)

                // ── Área de controle com fundo sólido ────────────────────────
                VStack(spacing: 8) {

                    // Caixa de diálogo
                    DialogBoxView(controller: dialogController)
                        .padding(.horizontal, 12)

                    // Grade 2×2 de botões de ataque
                    let attacks = battleManager.player.character.attacks
                    LazyVGrid(
                        columns: [GridItem(.flexible()), GridItem(.flexible())],
                        spacing: 8
                    ) {
                        ForEach(attacks.indices, id: \.self) { i in
                            let attack = attacks[i]
                            BattleActionButton(
                                icon: i < attackIcons.count ? attackIcons[i] : "⚡",
                                label: attack.name,
                                remaining: attack.remainingAttacks,
                                isSelected: i == 0,
                                isDisabled: !battleManager.isPlayerTurn || attack.remainingAttacks <= 0
                            ) {
                                battleManager.playerAttack(attackIndex: i)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(controlBg)
                .padding(.bottom, 20)
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .onAppear {
            loadSprites()
            battleManager.battleProtocol = self
            battleManager.dialogAction = { text in
                await DialogController.shared.show(text)
            }
            battleManager.animationAction = { attack, isPlayerAttack in
                await self.dispatch(attack: attack, isPlayer: isPlayerAttack)
            }
            Task {
                await DialogController.shared.show("O que \(battleManager.player.character.name) vai fazer?")
            }
        }
    }
}

// MARK: - BattleManagerProtocol

extension BattleView: BattleManagerProtocol {
    func battleDidEnd() {
        router.navigate(to: .select)
    }
}

// MARK: - Sprites

extension BattleView {
    private func loadSprites() {
        if let playerBackSprite = battleManager.player.character.sprites.backSprite {
            battleManager.player.spriteName = playerBackSprite
        }
        if let enemyFrontSprite = battleManager.enemy.character.sprites.frontSprite {
            battleManager.enemy.spriteName = enemyFrontSprite
        }
    }
}

// MARK: - Preview

#Preview {
    BattleView(player: Steve(), enemy: Zombie())
        .environmentObject(Router())
}
