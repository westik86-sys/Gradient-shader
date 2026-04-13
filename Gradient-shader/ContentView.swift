//
//  ContentView.swift
//  Gradient-shader
//
//  Created by Павел Коростелев on 13.04.2026.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            MetalGradientView()
                .ignoresSafeArea()

            VStack {
                HStack {
                    Button(action: {}) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.9))
                            .frame(width: 30, height: 30)
                            .background(.white.opacity(0.06))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)

                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)

                Spacer()

                Text("Shader\nAnimation")
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(5)
                    .shadow(color: .black.opacity(0.45), radius: 8, x: 0, y: 3)
                    .padding(.horizontal, 28)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Spacer()

                Text("Dark Appearance")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.75))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 7)
                    .background(.white.opacity(0.10))
                    .clipShape(Capsule())
                    .padding(.bottom, 26)
            }
        }
    }
}

#Preview {
    ContentView()
}
