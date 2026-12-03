//
//  LogDebug.swift
//  RPGMinecraft
//
//  Created by Thiago de Oliveira Sousa on 23/03/26.
//

import Foundation

func logDebug(_ mensagem: String, file: String = #fileID, line: Int = #line) {
    let nomeArquivo = URL(fileURLWithPath: file).lastPathComponent
    print("[\(nomeArquivo):\(line)] \(mensagem)")
}
