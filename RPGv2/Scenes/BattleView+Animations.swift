//
//  BattleView+Animations.swift
//  RPGv2
//
//  Created by Thiago de Oliveira Sousa on 03/12/26.
//

import SwiftUI

// MARK: - Animation State

struct BattleAnimationState {
    // Offset do sprite (movimento de avanço/recuo)
    var playerOffset: CGFloat = 0
    var enemyOffset: CGFloat = 0

    // Rotação para o shake de dano e recuo
    var playerShake: CGFloat = 0
    var enemyShake: CGFloat = 0

    // Flash de dano recebido (cor sobreposta ao sprite)
    var playerHitFlash: Bool = false
    var enemyHitFlash: Bool = false

    // Cor do flash — vermelho para físico, roxo para magia, especial varia
    var playerFlashColor: Color = .red
    var enemyFlashColor: Color = .red

    // Escala para o bounce ao atacar
    var playerScale: CGFloat = 1.0
    var enemyScale: CGFloat = 1.0

    // Flash de tela inteira para habilidades especiais (Enderman)
    var screenFlashOpacity: Double = 0
    var screenFlashColor: Color = .purple
}

// MARK: - Animation Dispatcher

extension BattleView {

    /// Ponto de entrada: escolhe a animação certa com base no tipo do ataque.
    /// - Parameters:
    ///   - attack: O ataque que foi executado.
    ///   - isPlayer: `true` se quem atacou foi o player; `false` se foi o inimigo.
    @MainActor
    func dispatch(attack: Attack, isPlayer: Bool) async {
        switch attack.animationType {
        case .melee:
            await animateMelee(isPlayer: isPlayer)
        case .ranged:
            await animateRanged(isPlayer: isPlayer)
        case .selfBuff:
            await animateSelfBuff(isPlayer: isPlayer)
        case .special:
            await animateSpecial(isPlayer: isPlayer)
        }
    }
}

// MARK: - Melee Animation

extension BattleView {

    /// Atacante avança em direção ao alvo, recua, alvo treme e pisca vermelho.
    @MainActor
    private func animateMelee(isPlayer: Bool) async {
        let advance: CGFloat = isPlayer ? 60 : -60

        // 1. Atacante avança
        withAnimation(.easeOut(duration: 0.15)) {
            if isPlayer {
                animState.playerOffset = advance
                animState.playerScale = 1.1
            } else {
                animState.enemyOffset = advance
                animState.enemyScale = 1.1
            }
        }
        try? await Task.sleep(nanoseconds: 150_000_000)

        // 2. Atacante recua, alvo pisca vermelho
        withAnimation(.easeIn(duration: 0.1)) {
            if isPlayer {
                animState.playerOffset = 0
                animState.playerScale = 1.0
                animState.enemyFlashColor = .red
                animState.enemyHitFlash = true
            } else {
                animState.enemyOffset = 0
                animState.enemyScale = 1.0
                animState.playerFlashColor = .red
                animState.playerHitFlash = true
            }
        }

        // 3. Alvo treme
        await shakeSprite(isPlayer: !isPlayer)

        // 4. Remove flash
        try? await Task.sleep(nanoseconds: 300_000_000)
        withAnimation(.easeOut(duration: 0.15)) {
            if isPlayer { animState.enemyHitFlash = false }
            else        { animState.playerHitFlash = false }
        }
    }
}

// MARK: - Ranged Animation (poções, flechas)

extension BattleView {

    /// Atacante balança (como se arremessasse), alvo pisca roxo e treme.
    @MainActor
    private func animateRanged(isPlayer: Bool) async {
        // 1. Atacante balança para trás e depois para frente (gesto de arremesso)
        withAnimation(.easeOut(duration: 0.1)) {
            if isPlayer { animState.playerOffset = -15 }
            else        { animState.enemyOffset  =  15 }
        }
        try? await Task.sleep(nanoseconds: 100_000_000)

        withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) {
            if isPlayer { animState.playerOffset = 0 }
            else        { animState.enemyOffset  = 0 }
        }
        try? await Task.sleep(nanoseconds: 150_000_000)

        // 2. Alvo pisca roxo (efeito de magia)
        withAnimation(.easeIn(duration: 0.1)) {
            if isPlayer {
                animState.enemyFlashColor = .purple
                animState.enemyHitFlash = true
            } else {
                animState.playerFlashColor = .purple
                animState.playerHitFlash = true
            }
        }

        // 3. Alvo treme mais suavemente
        await shakeSprite(isPlayer: !isPlayer, intensity: 5)

        // 4. Remove flash
        try? await Task.sleep(nanoseconds: 300_000_000)
        withAnimation(.easeOut(duration: 0.2)) {
            if isPlayer { animState.enemyHitFlash = false }
            else        { animState.playerHitFlash = false }
        }
    }
}

// MARK: - Self Buff Animation (cura, encantamento)

extension BattleView {

    /// Atacante pulsa com leve crescimento e retorna — indica buff aplicado a si mesmo.
    @MainActor
    private func animateSelfBuff(isPlayer: Bool) async {
        // 1. Cresce levemente (burst de energia)
        withAnimation(.easeOut(duration: 0.2)) {
            if isPlayer { animState.playerScale = 1.15 }
            else        { animState.enemyScale  = 1.15 }
        }
        try? await Task.sleep(nanoseconds: 200_000_000)

        // 2. Volta com spring (sensação de leveza/cura)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.5)) {
            if isPlayer { animState.playerScale = 1.0 }
            else        { animState.enemyScale  = 1.0 }
        }
        try? await Task.sleep(nanoseconds: 350_000_000)
    }
}

// MARK: - Special Animation (teleporte, roubo)

extension BattleView {

    /// Flash roxo de tela inteira + shake no alvo — sinaliza habilidade fora do comum.
    @MainActor
    private func animateSpecial(isPlayer: Bool) async {
        // 1. Flash de tela com cor especial
        withAnimation(.easeIn(duration: 0.1)) {
            animState.screenFlashColor = .purple
            animState.screenFlashOpacity = 0.45
        }
        try? await Task.sleep(nanoseconds: 200_000_000)

        withAnimation(.easeOut(duration: 0.3)) {
            animState.screenFlashOpacity = 0
        }

        // 2. Atacante pisca (desaparece e reaparece)
        withAnimation(.easeOut(duration: 0.08)) {
            if isPlayer { animState.playerScale = 0.0 }
            else        { animState.enemyScale  = 0.0 }
        }
        try? await Task.sleep(nanoseconds: 150_000_000)

        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            if isPlayer { animState.playerScale = 1.0 }
            else        { animState.enemyScale  = 1.0 }
        }
        try? await Task.sleep(nanoseconds: 150_000_000)

        // 3. Alvo treme (sentiu o efeito)
        await shakeSprite(isPlayer: !isPlayer, intensity: 6)
    }
}

// MARK: - Shared Helpers

extension BattleView {

    /// Tremida sequencial no sprite indicado.
    /// - Parameters:
    ///   - isPlayer: Qual sprite treme.
    ///   - intensity: Ângulo máximo em graus (padrão 8).
    @MainActor
    func shakeSprite(isPlayer: Bool, intensity: CGFloat = 8) async {
        let factor = intensity / 8
        let angles: [CGFloat] = [8, -8, 6, -6, 3, 0].map { $0 * factor }
        let stepNs: UInt64 = 60_000_000 // 60ms por passo

        for angle in angles {
            withAnimation(.easeInOut(duration: 0.06)) {
                if isPlayer { animState.playerShake = angle }
                else        { animState.enemyShake  = angle }
            }
            try? await Task.sleep(nanoseconds: stepNs)
        }
    }
}
