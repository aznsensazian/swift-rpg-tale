import SwiftUI

/// A vector "sprite" for one of the five heroes. Each sprite is composed of
/// stacked SwiftUI Shapes, with a small idle bob animation and an attack
/// lunge animation. All five share a common silhouette: a tall, stylized
/// figure roughly 60×120 points, with class-specific accents.
struct CharacterSprite: View {
    @ObservedObject var character: Character
    var size: CGFloat = 100
    var attacking: Bool = false
    var isCurrentActor: Bool = false

    @State private var bob: CGFloat = 0
    @State private var lunge: CGFloat = 0

    var body: some View {
        ZStack {
            // Shadow oval
            Ellipse()
                .fill(Color.black.opacity(0.35))
                .frame(width: size * 0.6, height: size * 0.10)
                .offset(y: size * 0.55)

            heroBody
                .frame(width: size * 0.9, height: size * 1.4)
                .offset(x: lunge, y: bob - (isCurrentActor ? 4 : 0))
                .opacity(character.isDead ? 0.35 : 1)
                .grayscale(character.isDead ? 1 : 0)
                .overlay(
                    Group {
                        if isCurrentActor && !character.isDead {
                            Triangle()
                                .fill(character.job.accent)
                                .frame(width: 14, height: 14)
                                .offset(y: -size * 0.85)
                                .shadow(color: character.job.accent.opacity(0.7), radius: 8)
                        }
                    }
                )
        }
        .frame(width: size, height: size * 1.5)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                bob = -4
            }
        }
        .onChange(of: attacking) { _, newVal in
            if newVal {
                withAnimation(.easeOut(duration: 0.18)) { lunge = -28 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    withAnimation(.easeInOut(duration: 0.25)) { lunge = 0 }
                }
            }
        }
    }

    @ViewBuilder
    private var heroBody: some View {
        switch character.job {
        case .ranger:     RangerSprite(character: character)
        case .knight:     KnightSprite(character: character)
        case .darkKnight: DarkKnightSprite(character: character)
        case .blackMage:  BlackMageSprite(character: character)
        case .whiteMage:  WhiteMageSprite(character: character)
        }
    }
}

// MARK: - Individual job sprites

private struct RangerSprite: View {
    @ObservedObject var character: Character
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            ZStack {
                // Bow
                BowShape()
                    .stroke(Color(red: 0.35, green: 0.18, blue: 0.05), lineWidth: 2.5)
                    .frame(width: w * 0.6, height: h * 0.7)
                    .offset(x: -w * 0.35, y: -h * 0.05)

                // Cape
                CapeShape()
                    .fill(LinearGradient(colors: [Color(red: 0.65, green: 0.10, blue: 0.10),
                                                 Color(red: 0.30, green: 0.04, blue: 0.04)],
                                        startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.7, height: h * 0.5)
                    .offset(x: w * 0.05, y: h * 0.15)

                // Body / armor
                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient(colors: [Color(red: 0.85, green: 0.40, blue: 0.30),
                                                  Color(red: 0.40, green: 0.15, blue: 0.10)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.36, height: h * 0.35)
                    .offset(y: h * 0.10)

                // Belt
                Rectangle().fill(Color.black.opacity(0.6))
                    .frame(width: w * 0.36, height: 3)
                    .offset(y: h * 0.27)

                // Head
                Circle().fill(Color(red: 1.00, green: 0.86, blue: 0.74))
                    .frame(width: w * 0.22, height: w * 0.22)
                    .offset(y: -h * 0.15)
                // Hair
                Path { p in
                    p.move(to: CGPoint(x: w * 0.39, y: h * 0.20))
                    p.addCurve(to: CGPoint(x: w * 0.61, y: h * 0.20),
                               control1: CGPoint(x: w * 0.42, y: h * 0.08),
                               control2: CGPoint(x: w * 0.58, y: h * 0.08))
                }
                .fill(Color(red: 0.95, green: 0.90, blue: 0.80))
                .frame(width: w, height: h)

                // Bunny ears (Viera)
                ViearaEars()
                    .stroke(Color(red: 0.85, green: 0.78, blue: 0.66), lineWidth: 4)
                    .frame(width: w * 0.30, height: h * 0.32)
                    .offset(y: -h * 0.35)

                // Eyes
                HStack(spacing: 4) {
                    Circle().fill(Color.black).frame(width: 3, height: 4)
                    Circle().fill(Color.black).frame(width: 3, height: 4)
                }
                .offset(y: -h * 0.16)

                // Legs / boots
                HStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 2).fill(Color(red: 0.25, green: 0.15, blue: 0.08))
                        .frame(width: 8, height: h * 0.22)
                    RoundedRectangle(cornerRadius: 2).fill(Color(red: 0.25, green: 0.15, blue: 0.08))
                        .frame(width: 8, height: h * 0.22)
                }
                .offset(y: h * 0.36)
            }
        }
    }
}

private struct KnightSprite: View {
    @ObservedObject var character: Character
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width, h = proxy.size.height
            ZStack {
                // Shield
                ShieldShape()
                    .fill(LinearGradient(colors: [Color(red: 0.85, green: 0.88, blue: 0.95),
                                                  Color(red: 0.50, green: 0.55, blue: 0.62)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.40, height: h * 0.45)
                    .offset(x: -w * 0.30, y: h * 0.10)
                ShieldShape()
                    .stroke(Color(red: 0.40, green: 0.40, blue: 0.50), lineWidth: 2)
                    .frame(width: w * 0.40, height: h * 0.45)
                    .offset(x: -w * 0.30, y: h * 0.10)
                // Cross
                Rectangle().fill(Color.yellow.opacity(0.5))
                    .frame(width: 3, height: h * 0.25)
                    .offset(x: -w * 0.30, y: h * 0.10)
                Rectangle().fill(Color.yellow.opacity(0.5))
                    .frame(width: w * 0.20, height: 3)
                    .offset(x: -w * 0.30, y: h * 0.10)

                // Sword
                SwordShape(color: Color(red: 0.92, green: 0.96, blue: 1.00))
                    .frame(width: w * 0.18, height: h * 0.55)
                    .offset(x: w * 0.32, y: -h * 0.05)

                // Body — plate armor
                RoundedRectangle(cornerRadius: 8)
                    .fill(LinearGradient(colors: [Color(red: 0.70, green: 0.75, blue: 0.85),
                                                  Color(red: 0.35, green: 0.42, blue: 0.55)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.40, height: h * 0.40)
                    .offset(y: h * 0.10)
                // Pauldrons
                Capsule().fill(Color(red: 0.45, green: 0.50, blue: 0.62))
                    .frame(width: w * 0.55, height: h * 0.08)
                    .offset(y: -h * 0.03)
                // Belt
                Rectangle().fill(Color(red: 0.30, green: 0.20, blue: 0.10))
                    .frame(width: w * 0.40, height: 3)
                    .offset(y: h * 0.26)

                // Head
                Circle().fill(Color(red: 1.00, green: 0.83, blue: 0.70))
                    .frame(width: w * 0.22, height: w * 0.22)
                    .offset(y: -h * 0.20)
                // Hair (dark)
                Path { p in
                    p.move(to: CGPoint(x: w * 0.39, y: h * 0.16))
                    p.addLine(to: CGPoint(x: w * 0.40, y: h * 0.06))
                    p.addLine(to: CGPoint(x: w * 0.60, y: h * 0.06))
                    p.addLine(to: CGPoint(x: w * 0.61, y: h * 0.16))
                    p.closeSubpath()
                }.fill(Color(red: 0.20, green: 0.12, blue: 0.08))
                    .frame(width: w, height: h)

                // Eyes
                HStack(spacing: 4) {
                    Circle().fill(Color.black).frame(width: 3, height: 4)
                    Circle().fill(Color.black).frame(width: 3, height: 4)
                }
                .offset(y: -h * 0.21)

                // Legs
                HStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 2).fill(Color(red: 0.45, green: 0.45, blue: 0.55))
                        .frame(width: 10, height: h * 0.24)
                    RoundedRectangle(cornerRadius: 2).fill(Color(red: 0.45, green: 0.45, blue: 0.55))
                        .frame(width: 10, height: h * 0.24)
                }
                .offset(y: h * 0.36)
            }
        }
    }
}

private struct DarkKnightSprite: View {
    @ObservedObject var character: Character
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width, h = proxy.size.height
            ZStack {
                // Aura
                Circle().fill(RadialGradient(colors: [Color(red: 0.55, green: 0.20, blue: 0.65).opacity(0.55), .clear],
                                             center: .center, startRadius: 0, endRadius: w * 0.6))
                    .frame(width: w * 1.2, height: h * 0.9)
                    .offset(y: h * 0.05)

                // Cape — long, dark
                CapeShape()
                    .fill(LinearGradient(colors: [Color(red: 0.30, green: 0.06, blue: 0.06),
                                                  Color(red: 0.08, green: 0.02, blue: 0.02)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.9, height: h * 0.7)
                    .offset(y: h * 0.15)

                // Body / armor — black with red trim
                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient(colors: [Color(red: 0.15, green: 0.10, blue: 0.18),
                                                  Color(red: 0.04, green: 0.02, blue: 0.06)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.40, height: h * 0.42)
                    .offset(y: h * 0.10)

                // Chest trim
                Rectangle().fill(Color(red: 0.74, green: 0.18, blue: 0.22))
                    .frame(width: w * 0.40, height: 3)
                    .offset(y: h * 0.02)
                Rectangle().fill(Color(red: 0.74, green: 0.18, blue: 0.22))
                    .frame(width: 3, height: h * 0.30)
                    .offset(y: h * 0.13)

                // Sword — void blade
                ZStack {
                    SwordShape(color: Color(red: 0.85, green: 0.85, blue: 0.92))
                    SwordPath().stroke(Color(red: 0.55, green: 0.20, blue: 0.85).opacity(0.85), lineWidth: 2)
                }
                .shadow(color: Color(red: 0.55, green: 0.20, blue: 0.85).opacity(0.7), radius: 4)
                .frame(width: w * 0.20, height: h * 0.62)
                .offset(x: w * 0.32, y: -h * 0.05)

                // Pauldrons spiky
                Path { p in
                    p.move(to: CGPoint(x: w * 0.15, y: h * 0.05))
                    p.addLine(to: CGPoint(x: w * 0.30, y: -h * 0.02))
                    p.addLine(to: CGPoint(x: w * 0.32, y: h * 0.10))
                    p.closeSubpath()
                }.fill(Color(red: 0.15, green: 0.08, blue: 0.16))
                    .frame(width: w, height: h)
                Path { p in
                    p.move(to: CGPoint(x: w * 0.85, y: h * 0.05))
                    p.addLine(to: CGPoint(x: w * 0.70, y: -h * 0.02))
                    p.addLine(to: CGPoint(x: w * 0.68, y: h * 0.10))
                    p.closeSubpath()
                }.fill(Color(red: 0.15, green: 0.08, blue: 0.16))
                    .frame(width: w, height: h)

                // Head
                Circle().fill(Color(red: 0.95, green: 0.80, blue: 0.68))
                    .frame(width: w * 0.22, height: w * 0.22)
                    .offset(y: -h * 0.18)
                // Hair — messy brown
                Path { p in
                    p.move(to: CGPoint(x: w * 0.38, y: h * 0.16))
                    p.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.04),
                                   control: CGPoint(x: w * 0.40, y: h * 0.08))
                    p.addQuadCurve(to: CGPoint(x: w * 0.62, y: h * 0.18),
                                   control: CGPoint(x: w * 0.60, y: h * 0.06))
                }.stroke(Color(red: 0.30, green: 0.20, blue: 0.12), lineWidth: 8)
                    .frame(width: w, height: h)

                // Eyes (red glow)
                HStack(spacing: 4) {
                    Circle().fill(Color(red: 1.0, green: 0.40, blue: 0.30)).frame(width: 3, height: 4)
                        .shadow(color: .red, radius: 2)
                    Circle().fill(Color(red: 1.0, green: 0.40, blue: 0.30)).frame(width: 3, height: 4)
                        .shadow(color: .red, radius: 2)
                }
                .offset(y: -h * 0.18)

                // Legs
                HStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 2).fill(Color(red: 0.12, green: 0.08, blue: 0.15))
                        .frame(width: 10, height: h * 0.24)
                    RoundedRectangle(cornerRadius: 2).fill(Color(red: 0.12, green: 0.08, blue: 0.15))
                        .frame(width: 10, height: h * 0.24)
                }
                .offset(y: h * 0.36)
            }
        }
    }
}

private struct BlackMageSprite: View {
    @ObservedObject var character: Character
    @State private var pulse: CGFloat = 1.0
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width, h = proxy.size.height
            ZStack {
                // Robe
                RobeShape()
                    .fill(LinearGradient(colors: [Color(red: 0.30, green: 0.18, blue: 0.40),
                                                  Color(red: 0.10, green: 0.05, blue: 0.18)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.55, height: h * 0.55)
                    .offset(y: h * 0.20)

                // Belt purple
                Rectangle().fill(Color(red: 0.85, green: 0.55, blue: 0.95))
                    .frame(width: w * 0.55, height: 3)
                    .offset(y: h * 0.20)

                // Staff
                StaffShape(crystalColor: Color(red: 0.78, green: 0.40, blue: 0.95))
                    .frame(width: w * 0.15, height: h * 0.80)
                    .offset(x: w * 0.30, y: -h * 0.05)
                    .scaleEffect(pulse)

                // Head
                Circle().fill(Color(red: 1.00, green: 0.86, blue: 0.74))
                    .frame(width: w * 0.20, height: w * 0.20)
                    .offset(y: -h * 0.17)
                // Witch hat
                WitchHat()
                    .fill(LinearGradient(colors: [Color(red: 0.18, green: 0.10, blue: 0.30),
                                                  Color(red: 0.05, green: 0.03, blue: 0.12)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.48, height: h * 0.40)
                    .offset(y: -h * 0.32)

                // Pale silver hair under hat
                Path { p in
                    p.move(to: CGPoint(x: w * 0.40, y: h * 0.14))
                    p.addLine(to: CGPoint(x: w * 0.30, y: h * 0.40))
                    p.addLine(to: CGPoint(x: w * 0.34, y: h * 0.40))
                    p.addLine(to: CGPoint(x: w * 0.45, y: h * 0.16))
                    p.closeSubpath()
                }.fill(Color(red: 0.92, green: 0.88, blue: 0.80))
                    .frame(width: w, height: h)

                // Eyes (violet)
                HStack(spacing: 3) {
                    Circle().fill(Color(red: 0.55, green: 0.30, blue: 0.85)).frame(width: 3, height: 4)
                    Circle().fill(Color(red: 0.55, green: 0.30, blue: 0.85)).frame(width: 3, height: 4)
                }
                .offset(y: -h * 0.17)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                pulse = 1.08
            }
        }
    }
}

private struct WhiteMageSprite: View {
    @ObservedObject var character: Character
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width, h = proxy.size.height
            ZStack {
                // Robe
                RobeShape()
                    .fill(LinearGradient(colors: [Color(red: 0.96, green: 0.94, blue: 0.86),
                                                  Color(red: 0.70, green: 0.62, blue: 0.50)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.60, height: h * 0.55)
                    .offset(y: h * 0.20)

                // Trim
                Rectangle().fill(Color(red: 0.85, green: 0.65, blue: 0.18))
                    .frame(width: w * 0.55, height: 3)
                    .offset(y: h * 0.42)
                Rectangle().fill(Color(red: 0.85, green: 0.65, blue: 0.18))
                    .frame(width: w * 0.55, height: 3)
                    .offset(y: h * 0.18)

                // Crozier (ankh staff)
                AnkhStaff()
                    .stroke(Color(red: 0.85, green: 0.65, blue: 0.18), lineWidth: 3)
                    .frame(width: w * 0.40, height: h * 0.65)
                    .offset(x: w * 0.30, y: -h * 0.05)

                // Hood
                HoodShape()
                    .fill(Color(red: 0.96, green: 0.94, blue: 0.86))
                    .frame(width: w * 0.50, height: h * 0.30)
                    .offset(y: -h * 0.25)

                // Head
                Circle().fill(Color(red: 1.00, green: 0.86, blue: 0.74))
                    .frame(width: w * 0.20, height: w * 0.20)
                    .offset(y: -h * 0.17)

                // Cat ears (Miqo'te style)
                Path { p in
                    p.move(to: CGPoint(x: w * 0.40, y: h * 0.04))
                    p.addLine(to: CGPoint(x: w * 0.36, y: -h * 0.04))
                    p.addLine(to: CGPoint(x: w * 0.45, y: h * 0.02))
                    p.closeSubpath()
                    p.move(to: CGPoint(x: w * 0.60, y: h * 0.04))
                    p.addLine(to: CGPoint(x: w * 0.64, y: -h * 0.04))
                    p.addLine(to: CGPoint(x: w * 0.55, y: h * 0.02))
                    p.closeSubpath()
                }.fill(Color(red: 0.92, green: 0.88, blue: 0.80))
                    .frame(width: w, height: h)

                // Eyes
                HStack(spacing: 3) {
                    Circle().fill(Color(red: 0.50, green: 0.65, blue: 0.95)).frame(width: 3, height: 4)
                    Circle().fill(Color(red: 0.50, green: 0.65, blue: 0.95)).frame(width: 3, height: 4)
                }
                .offset(y: -h * 0.17)
            }
        }
    }
}

// MARK: - Shapes

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        p.closeSubpath()
        return p
    }
}

struct BowShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY),
                       control: CGPoint(x: rect.maxX, y: rect.midY))
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        return p
    }
}

struct ViearaEars: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + rect.width * 0.30, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.minX + rect.width * 0.20, y: rect.minY),
                       control: CGPoint(x: rect.minX, y: rect.midY))
        p.move(to: CGPoint(x: rect.minX + rect.width * 0.70, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.minX + rect.width * 0.80, y: rect.minY),
                       control: CGPoint(x: rect.maxX, y: rect.midY))
        return p
    }
}

struct CapeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + rect.width * 0.2, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.2, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct ShieldShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.2))
        p.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY),
                       control: CGPoint(x: rect.maxX, y: rect.maxY * 0.85))
        p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.2),
                       control: CGPoint(x: rect.minX, y: rect.maxY * 0.85))
        p.closeSubpath()
        return p
    }
}

struct SwordPath: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let mid = rect.midX
        p.move(to: CGPoint(x: mid, y: rect.minY))
        p.addLine(to: CGPoint(x: mid + rect.width * 0.15, y: rect.minY + rect.height * 0.05))
        p.addLine(to: CGPoint(x: mid + rect.width * 0.15, y: rect.minY + rect.height * 0.70))
        p.addLine(to: CGPoint(x: mid - rect.width * 0.15, y: rect.minY + rect.height * 0.70))
        p.addLine(to: CGPoint(x: mid - rect.width * 0.15, y: rect.minY + rect.height * 0.05))
        p.closeSubpath()
        p.move(to: CGPoint(x: mid - rect.width * 0.40, y: rect.minY + rect.height * 0.68))
        p.addLine(to: CGPoint(x: mid + rect.width * 0.40, y: rect.minY + rect.height * 0.68))
        p.addLine(to: CGPoint(x: mid + rect.width * 0.40, y: rect.minY + rect.height * 0.74))
        p.addLine(to: CGPoint(x: mid - rect.width * 0.40, y: rect.minY + rect.height * 0.74))
        p.closeSubpath()
        p.move(to: CGPoint(x: mid - rect.width * 0.10, y: rect.minY + rect.height * 0.74))
        p.addLine(to: CGPoint(x: mid + rect.width * 0.10, y: rect.minY + rect.height * 0.74))
        p.addLine(to: CGPoint(x: mid + rect.width * 0.10, y: rect.maxY))
        p.addLine(to: CGPoint(x: mid - rect.width * 0.10, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct SwordShape: View {
    let color: Color
    var body: some View {
        SwordPath().fill(color)
    }
}

struct RobeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX - rect.width * 0.15, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX + rect.width * 0.15, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct StaffShape: View {
    let crystalColor: Color
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width, h = proxy.size.height
            ZStack {
                // shaft
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color(red: 0.25, green: 0.15, blue: 0.08))
                    .frame(width: 3, height: h * 0.85)
                    .offset(y: h * 0.05)
                // crystal head
                Diamond()
                    .fill(LinearGradient(colors: [crystalColor.opacity(0.9), crystalColor.opacity(0.4)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.9, height: h * 0.25)
                    .offset(y: -h * 0.35)
                    .shadow(color: crystalColor.opacity(0.6), radius: 6)
            }
        }
    }
}

struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        p.closeSubpath()
        return p
    }
}

struct WitchHat: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        // Brim
        p.addEllipse(in: CGRect(x: rect.minX, y: rect.maxY - rect.height * 0.18,
                                width: rect.width, height: rect.height * 0.20))
        // Cone
        p.move(to: CGPoint(x: rect.midX + rect.width * 0.05, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX + rect.width * 0.35, y: rect.maxY - rect.height * 0.08))
        p.addLine(to: CGPoint(x: rect.midX - rect.width * 0.35, y: rect.maxY - rect.height * 0.08))
        p.closeSubpath()
        return p
    }
}

struct HoodShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY),
                       control: CGPoint(x: rect.midX, y: rect.minY - rect.height * 0.2))
        p.closeSubpath()
        return p
    }
}

struct AnkhStaff: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        // shaft
        p.move(to: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.18))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        // loop
        p.addEllipse(in: CGRect(x: rect.midX - rect.width * 0.20,
                                y: rect.minY,
                                width: rect.width * 0.40,
                                height: rect.height * 0.30))
        // crossbar
        p.move(to: CGPoint(x: rect.midX - rect.width * 0.30, y: rect.minY + rect.height * 0.30))
        p.addLine(to: CGPoint(x: rect.midX + rect.width * 0.30, y: rect.minY + rect.height * 0.30))
        return p
    }
}

