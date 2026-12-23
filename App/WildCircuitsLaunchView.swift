import SwiftUI

/// The launch splash: a full-bleed deep obsidian field with one small
/// frosted-glass orb centered in the negative space and no text. The orb,
/// its rim light and the whisper-soft halo are drawn in code, so the screen
/// stays crisp at every size and never stretches a bitmap logo. It holds
/// briefly while the session restores, then fades into the first app screen.
struct WildCircuitsLaunchView: View {
    /// The capture fixture shows the orb at rest; normal launches let it
    /// settle in from a slightly smaller scale.
    var animated = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var visible = false

    var body: some View {
        ZStack {
            LaunchPalette.obsidian
                .ignoresSafeArea()

            // Titanium sheen: a soft bloom behind the orb that reaches zero
            // before the screen edges, so there is no vignette or seam.
            RadialGradient(
                stops: [
                    .init(color: LaunchPalette.titanium.opacity(0.11), location: 0),
                    .init(color: LaunchPalette.titanium.opacity(0.04), location: 0.38),
                    .init(color: .clear, location: 1),
                ],
                center: .center,
                startRadius: 0,
                endRadius: 460
            )
            .ignoresSafeArea()

            FrostedOrbView(diameter: 84)
                .scaleEffect(visible || reduceMotion ? 1 : 0.92)
                .opacity(visible || reduceMotion ? 1 : 0)
        }
        .accessibilityHidden(true)
        .onAppear {
            guard !visible else { return }
            if reduceMotion || !animated {
                visible = true
            } else {
                withAnimation(.easeOut(duration: 0.65)) { visible = true }
            }
        }
    }
}

/// A small frosted-glass sphere: a cool translucent body lit from the upper
/// left, a directional rim, a soft specular highlight and a faint bounce
/// light. Vector drawing keeps the silhouette crisp on every display.
struct FrostedOrbView: View {
    var diameter: CGFloat = 84

    var body: some View {
        ZStack {
            // Whisper-soft halo.
            Circle()
                .fill(
                    RadialGradient(
                        stops: [
                            .init(color: Color(red: 0.86, green: 0.90, blue: 1.0).opacity(0.22), location: 0),
                            .init(color: Color(red: 0.78, green: 0.84, blue: 1.0).opacity(0.07), location: 0.42),
                            .init(color: .clear, location: 1),
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: diameter * 1.15
                    )
                )
                .frame(width: diameter * 2.3, height: diameter * 2.3)

            // Frosted glass body.
            Circle()
                .fill(
                    RadialGradient(
                        stops: [
                            .init(color: Color(white: 0.80).opacity(0.62), location: 0),
                            .init(color: Color(white: 0.52).opacity(0.42), location: 0.45),
                            .init(color: Color(white: 0.28).opacity(0.46), location: 0.82),
                            .init(color: Color(white: 0.40).opacity(0.54), location: 1),
                        ],
                        center: UnitPoint(x: 0.34, y: 0.28),
                        startRadius: 0,
                        endRadius: diameter * 0.82
                    )
                )
                .overlay {
                    Circle()
                        .fill(
                            LinearGradient(
                                stops: [
                                    .init(color: Color.white.opacity(0.26), location: 0),
                                    .init(color: .clear, location: 0.5),
                                    .init(color: Color.black.opacity(0.28), location: 1),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .overlay {
                    // Soft top-left highlight.
                    Ellipse()
                        .fill(Color.white)
                        .frame(width: diameter * 0.40, height: diameter * 0.19)
                        .blur(radius: diameter * 0.055)
                        .opacity(0.72)
                        .rotationEffect(.degrees(-28))
                        .offset(x: -diameter * 0.17, y: -diameter * 0.23)
                }
                .overlay {
                    // Tiny core glint.
                    Circle()
                        .fill(Color.white)
                        .frame(width: diameter * 0.07, height: diameter * 0.07)
                        .blur(radius: diameter * 0.018)
                        .opacity(0.85)
                        .offset(x: -diameter * 0.21, y: -diameter * 0.27)
                }
                .overlay {
                    // Faint bounce light, lower right.
                    Ellipse()
                        .fill(Color(red: 0.80, green: 0.86, blue: 1.0))
                        .frame(width: diameter * 0.34, height: diameter * 0.16)
                        .blur(radius: diameter * 0.07)
                        .opacity(0.22)
                        .rotationEffect(.degrees(-28))
                        .offset(x: diameter * 0.20, y: diameter * 0.30)
                }
                .overlay {
                    // Directional rim.
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                stops: [
                                    .init(color: Color.white.opacity(0.82), location: 0),
                                    .init(color: Color.white.opacity(0.12), location: 0.42),
                                    .init(color: Color.white.opacity(0.04), location: 0.72),
                                    .init(color: Color.white.opacity(0.30), location: 1),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.25
                        )
                }
                .frame(width: diameter, height: diameter)
        }
        .frame(width: diameter * 2.3, height: diameter * 2.3)
    }
}

/// The launch colors, kept separate from the adaptive app tokens because the
/// splash is always deep obsidian, in light and dark appearance alike.
enum LaunchPalette {
    static let obsidian = Color(red: 0.027, green: 0.027, blue: 0.039)
    static let titanium = Color(red: 0.72, green: 0.78, blue: 0.90)
}
