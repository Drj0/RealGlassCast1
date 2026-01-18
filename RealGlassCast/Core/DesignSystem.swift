//
//  DesignSystem.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import SwiftUI

// MARK: - Liquid Glass Modifiers

extension View {
    /// Applies a liquid glass effect with blur, gloss gradient, and border.
    func glassEffect(
        cornerRadius: CGFloat = 20,
        opacity: CGFloat = 0.6
    ) -> some View {
        self.modifier(GlassModifier(cornerRadius: cornerRadius, opacity: opacity))
    }
}

struct GlassModifier: ViewModifier {
    let cornerRadius: CGFloat
    let opacity: CGFloat
    
    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial.opacity(opacity))
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
            }
            .overlay {
                // Gloss Gradient
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            stops: [
                                .init(color: .white.opacity(0.5), location: 0),
                                .init(color: .white.opacity(0.2), location: 0.2),
                                .init(color: .white.opacity(0.05), location: 0.4),
                                .init(color: .clear, location: 0.5),
                                .init(color: .white.opacity(0.1), location: 0.8),
                                .init(color: .white.opacity(0.3), location: 1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .overlay {
                // Inner Shine
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.15),
                                .white.opacity(0.05),
                                .clear,
                                .clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .allowsHitTesting(false)
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

// MARK: - Glass Effect Container

struct GlassEffectContainer<Content: View>: View {
    let content: Content
    let cornerRadius: CGFloat
    let opacity: CGFloat
    
    init(
        cornerRadius: CGFloat = 20,
        opacity: CGFloat = 0.6,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.opacity = opacity
        self.content = content()
    }
    
    var body: some View {
        content
            .padding()
            .glassEffect(cornerRadius: cornerRadius, opacity: opacity)
    }
}
