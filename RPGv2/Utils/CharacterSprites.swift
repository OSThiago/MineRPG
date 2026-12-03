//
//  PlayerSprites.swift
//  RPGv2
//
//  Created by Thiago de Oliveira Sousa on 19/11/26.
//

struct CharacterSprites {
    let selectSprite: String
    let frontSprite: String?
    let backSprite: String?
    
    init(selectSprite: String,
         frontSprite: String? = nil,
         backSprite: String? = nil
    ) {
        self.selectSprite = selectSprite
        self.frontSprite = frontSprite
        self.backSprite = backSprite
    }
}
