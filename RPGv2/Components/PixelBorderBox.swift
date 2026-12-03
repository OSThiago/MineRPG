//
//  PixelBorderBox.swift
//  RPGv2
//

import SwiftUI

/// Caixa bege com bordas estilo pixelado (cantos escuros), igual aos painéis Pokémon/RPG da referência.
struct PixelBorderBox: View {
    private let beige       = Color(red: 0.96, green: 0.93, blue: 0.82)
    private let borderDark  = Color(red: 0.30, green: 0.30, blue: 0.45)
    private let borderLight = Color(red: 0.60, green: 0.60, blue: 0.75)
    private let cornerSize: CGFloat = 7

    var body: some View {
        ZStack {
            // Fundo bege
            RoundedRectangle(cornerRadius: 4)
                .fill(beige)

            // Borda externa escura
            RoundedRectangle(cornerRadius: 5)
                .stroke(borderDark, lineWidth: 3)

            // Borda interna clara (highlight)
            RoundedRectangle(cornerRadius: 3)
                .stroke(borderLight, lineWidth: 1.5)
                .padding(3)

            // Quadradinhos de pixel nos 4 cantos
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                let s = cornerSize
                Group {
                    Rectangle().fill(borderDark).frame(width: s, height: s).position(x: s / 2, y: s / 2)
                    Rectangle().fill(borderDark).frame(width: s, height: s).position(x: w - s / 2, y: s / 2)
                    Rectangle().fill(borderDark).frame(width: s, height: s).position(x: s / 2, y: h - s / 2)
                    Rectangle().fill(borderDark).frame(width: s, height: s).position(x: w - s / 2, y: h - s / 2)
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color(red: 0.4, green: 0.6, blue: 0.3).ignoresSafeArea()
        PixelBorderBox()
            .frame(width: 200, height: 80)
            .padding()
    }
}
