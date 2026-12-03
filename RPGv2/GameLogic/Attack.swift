//
//  Attack.swift
//  RPGMinecraft
//
//  Created by Thiago de Oliveira Sousa on 31/12/25.
//

/// Tipo de animação associado a cada ataque.
/// O gerenciador em BattleView+Animations usa esse valor para escolher a animação certa.
enum AttackAnimationType {
    /// Ataque corpo a corpo: atacante avança, alvo treme e pisca vermelho.
    case melee
    /// Ataque à distância (poção, flecha): sprite balança e alvo pisca roxo/verde.
    case ranged
    /// Buff no próprio personagem: sprite pulsa com brilho dourado.
    case selfBuff
    /// Habilidade especial sem dano direto (teleporte, roubo): flash de tela + shake.
    case special
}

class Attack {
    let id: Int
    let name: String
    let damage: Int
    var critical: Int = 0
    var remainingAttacks: Int = 0
    var attackDiolog: String = ""
    let animationType: AttackAnimationType

    private let quantityAttacks: Int
    
    init(id: Int,
         name: String,
         amount: Int,
         quantity: Int,
         animationType: AttackAnimationType = .melee
    ) {
        self.id = id
        self.name = name
        self.damage = amount
        self.quantityAttacks = quantity
        self.remainingAttacks = quantity
        self.animationType = animationType
    }
    
    func increaseCritical(buffer: Int) {
        critical += buffer
    }
    
    func decraseAttacksRemaining(quantity: Int) {
        let min = 0
        self.remainingAttacks -= quantity
        if self.remainingAttacks < min {
            self.remainingAttacks = min
        }
    }
    
    func resetAttacksRemaining() {
        self.remainingAttacks = quantityAttacks
    }
    
    func setAttackdialog(_ dialog: String) {
        self.attackDiolog = dialog
    }
}
