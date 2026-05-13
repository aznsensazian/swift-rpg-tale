import SwiftUI

/// Overlay shown above the battle scene while an ability animates.
struct AbilityEffectOverlay: View {
    let effect: EffectInstance
    @State private var t: CGFloat = 0

    var body: some View {
        ZStack {
            switch effect.animation {
            case .slash, .pierce:    slash
            case .arrowVolley:       arrows
            case .fireBurst:         fire
            case .iceShards:         ice
            case .thunderbolt:       thunder
            case .shadowWave:        shadow
            case .holyBeam:          holy
            case .heal:              healLight
            case .windCutter:        wind
            case .meteor:            meteor
            case .ultimaSurge:       ultima
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 0.7)) { t = 1 }
        }
        .allowsHitTesting(false)
    }

    private var slash: some View {
        GeometryReader { proxy in
            ZStack {
                Path { p in
                    p.move(to: CGPoint(x: proxy.size.width * 0.30, y: proxy.size.height * 0.30))
                    p.addLine(to: CGPoint(x: proxy.size.width * 0.70, y: proxy.size.height * 0.70))
                }.stroke(LinearGradient(colors: [Color.white, Color.red.opacity(0.5)],
                                         startPoint: .leading, endPoint: .trailing),
                                style: StrokeStyle(lineWidth: 8 + t * 12, lineCap: .round))
                    .opacity(1 - Double(t))
                    .blur(radius: 2)
                Path { p in
                    p.move(to: CGPoint(x: proxy.size.width * 0.40, y: proxy.size.height * 0.20))
                    p.addLine(to: CGPoint(x: proxy.size.width * 0.80, y: proxy.size.height * 0.60))
                }.stroke(Color.white, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .opacity(1 - Double(t))
            }
        }
    }

    private var arrows: some View {
        GeometryReader { proxy in
            ForEach(0..<7) { i in
                Path { p in
                    let y = proxy.size.height * (0.25 + CGFloat(i) * 0.07)
                    p.move(to: CGPoint(x: proxy.size.width * (0.10 - t * 0.30),
                                       y: y - 30))
                    p.addLine(to: CGPoint(x: proxy.size.width * (0.30 + t * 0.50),
                                          y: y))
                }.stroke(Color.white, lineWidth: 2)
                .opacity(1 - Double(t * 0.7))
            }
        }
    }

    private var fire: some View {
        GeometryReader { proxy in
            ZStack {
                Circle().fill(RadialGradient(colors: [Color.yellow, Color.red, .clear],
                                              center: .center, startRadius: 0, endRadius: 200))
                    .frame(width: proxy.size.width * 0.7, height: proxy.size.width * 0.7)
                    .scaleEffect(0.2 + t)
                    .opacity(1 - Double(t))
                    .blur(radius: 4)
                ForEach(0..<12) { i in
                    let angle = CGFloat(i) / 12 * .pi * 2
                    Circle().fill(Color.orange)
                        .frame(width: 12, height: 12)
                        .offset(x: cos(angle) * 80 * t, y: sin(angle) * 80 * t)
                        .opacity(1 - Double(t))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
    }

    private var ice: some View {
        GeometryReader { proxy in
            ForEach(0..<10) { i in
                let angle = CGFloat(i) / 10 * .pi * 2
                Diamond().fill(Color(red: 0.65, green: 0.90, blue: 1.0))
                    .frame(width: 18, height: 36)
                    .shadow(color: .cyan, radius: 6)
                    .position(x: proxy.size.width / 2 + cos(angle) * 100 * t,
                              y: proxy.size.height / 2 + sin(angle) * 100 * t)
                    .opacity(1 - Double(t))
            }
        }
    }

    private var thunder: some View {
        GeometryReader { proxy in
            Path { p in
                p.move(to: CGPoint(x: proxy.size.width * 0.5, y: 0))
                var x = proxy.size.width * 0.5
                var y: CGFloat = 0
                while y < proxy.size.height {
                    x += CGFloat.random(in: -30...30)
                    y += 30
                    p.addLine(to: CGPoint(x: x, y: y))
                }
            }.stroke(LinearGradient(colors: [Color.yellow, Color.white],
                                     startPoint: .top, endPoint: .bottom),
                            style: StrokeStyle(lineWidth: 5 + t * 8, lineCap: .round, lineJoin: .miter))
            .shadow(color: .yellow, radius: 10)
            .opacity(1 - Double(t * 0.8))
        }
    }

    private var shadow: some View {
        GeometryReader { proxy in
            ZStack {
                ForEach(0..<6) { i in
                    Circle().fill(RadialGradient(colors: [Color(red: 0.55, green: 0.10, blue: 0.85),
                                                          Color.black, .clear],
                                                  center: .center,
                                                  startRadius: 0, endRadius: 120))
                        .frame(width: 220, height: 220)
                        .offset(x: cos(Double(i) * 1.0 + Double(t) * 4) * 40,
                                y: sin(Double(i) * 1.0 + Double(t) * 4) * 30)
                        .opacity(0.6 * (1 - Double(t)))
                        .blur(radius: 8)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }

    private var holy: some View {
        GeometryReader { proxy in
            ZStack {
                Rectangle().fill(LinearGradient(colors: [.clear, Color.yellow.opacity(0.6), .clear],
                                                 startPoint: .top, endPoint: .bottom))
                    .frame(width: 80 + t * 200)
                    .blur(radius: 5)
                    .opacity(1 - Double(t * 0.6))
                ForEach(0..<14) { i in
                    Circle().fill(Color.white)
                        .frame(width: 5, height: 5)
                        .position(x: proxy.size.width / 2 + CGFloat(i - 7) * 12,
                                  y: proxy.size.height / 2 + sin(Double(i) + Double(t * 4)) * 30)
                        .opacity(1 - Double(t))
                        .shadow(color: .yellow, radius: 6)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }

    private var healLight: some View {
        GeometryReader { proxy in
            ZStack {
                Circle().fill(RadialGradient(colors: [Color.white, Color.green.opacity(0.4), .clear],
                                              center: .center, startRadius: 0, endRadius: 220))
                    .frame(width: 320, height: 320)
                    .opacity(1 - Double(t))
                    .blur(radius: 6)
                ForEach(0..<10) { i in
                    Image(systemName: "sparkle")
                        .foregroundColor(.green)
                        .position(x: proxy.size.width / 2 + cos(Double(i)) * 60 * (1 + Double(t)),
                                  y: proxy.size.height / 2 + sin(Double(i)) * 80 * (1 + Double(t)))
                        .opacity(1 - Double(t))
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }

    private var wind: some View {
        GeometryReader { proxy in
            ForEach(0..<8) { i in
                Path { p in
                    p.move(to: CGPoint(x: -100, y: proxy.size.height * (0.2 + CGFloat(i) * 0.1)))
                    p.addQuadCurve(
                        to: CGPoint(x: proxy.size.width + 100, y: proxy.size.height * (0.2 + CGFloat(i) * 0.1) + 30),
                        control: CGPoint(x: proxy.size.width / 2, y: proxy.size.height * (0.2 + CGFloat(i) * 0.1) - 30))
                }.stroke(Color.green.opacity(0.6), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .opacity(1 - Double(t))
            }
        }
    }

    private var meteor: some View {
        GeometryReader { proxy in
            ZStack {
                Circle().fill(LinearGradient(colors: [Color.red, Color.yellow, Color.white],
                                              startPoint: .top, endPoint: .bottom))
                    .frame(width: 100, height: 100)
                    .shadow(color: .orange, radius: 12)
                    .position(x: proxy.size.width * (0.2 + 0.6 * t),
                              y: proxy.size.height * (0.0 + 0.8 * t))
                Circle().fill(RadialGradient(colors: [Color.orange, .clear],
                                              center: .center, startRadius: 0, endRadius: 220))
                    .frame(width: 380, height: 380)
                    .position(x: proxy.size.width * 0.8, y: proxy.size.height * 0.8)
                    .opacity(t > 0.8 ? Double((t - 0.8) * 5) : 0)
            }
        }
    }

    private var ultima: some View {
        GeometryReader { proxy in
            ZStack {
                Circle().fill(RadialGradient(colors: [Color.white, Color.purple, .black],
                                              center: .center, startRadius: 0, endRadius: 240))
                    .frame(width: 480, height: 480)
                    .opacity(1 - Double(t * 0.5))
                    .scaleEffect(0.3 + t)
                    .blur(radius: 8)
                ForEach(0..<20) { i in
                    let a = Double(i) / 20 * .pi * 2
                    Circle().fill(Color.white)
                        .frame(width: 6, height: 6)
                        .position(x: proxy.size.width / 2 + cos(a) * 180 * t,
                                  y: proxy.size.height / 2 + sin(a) * 180 * t)
                        .shadow(color: .purple, radius: 6)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}

/// Floating damage / heal number that drifts upward and fades.
struct FloatingNumberView: View {
    let value: Int
    let color: Color
    let critical: Bool

    @State private var t: CGFloat = 0

    var body: some View {
        Text(critical ? "\(value)!" : "\(value)")
            .font(.system(size: critical ? 28 : 22, weight: .heavy, design: .rounded))
            .foregroundColor(color)
            .shadow(color: .black, radius: 2, x: 1, y: 1)
            .offset(y: -t * 50)
            .opacity(1 - Double(t))
            .onAppear {
                withAnimation(.easeOut(duration: 1.1)) { t = 1 }
            }
    }
}
