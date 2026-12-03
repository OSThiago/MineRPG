//
//  DialogBoxView.swift
//  RPGv2
//
//  Created by Thiago de Oliveira Sousa on 08/11/26.
//

import SwiftUI

/// Caixa de diálogo estilo RPG que exibe texto letra por letra.
/// Observa um DialogController e permanece sempre visível na tela de batalha.
struct DialogBoxView: View {

    @ObservedObject var controller: DialogController

    var body: some View {
        ZStack(alignment: .leading) {
            PixelBorderBox()

            Text(controller.isVisible ? controller.displayedText : " ")
                .font(.system(size: 17, weight: .medium, design: .monospaced))
                .foregroundColor(.black)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 90)
    }
}

// MARK: - Preview

#Preview {
    struct PreviewWrapper: View {
        @StateObject var controller = DialogController()

        var body: some View {
            ZStack {
                Color(red: 0.4, green: 0.6, blue: 0.3).ignoresSafeArea()
                VStack {
                    Spacer()
                    DialogBoxView(controller: controller)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                }
            }
            .task {
                await controller.show("O que STEVE vai fazer?")
            }
        }
    }
    return PreviewWrapper()
}
