import SwiftUI

// The kawaii padlock, sibling of Pocketbook's coin purse (bow, gold, sparkles).
struct LockMark: View {
    var size: CGFloat = 92
    var animated: Bool = false

    @State private var sway = false

    var body: some View {
        ZStack {
            // shackle
            ShacklePath()
                .stroke(Color(hex: 0xD9AE7C), style: StrokeStyle(lineWidth: size * 0.14, lineCap: .round))
            ShacklePath()
                .stroke(Color(hex: 0xF7E7B4), style: StrokeStyle(lineWidth: size * 0.088, lineCap: .round))

            // body
            RoundedRectangle(cornerRadius: size * 0.17)
                .fill(Color(hex: 0xF2C3D8))
                .overlay(RoundedRectangle(cornerRadius: size * 0.17).stroke(Color(hex: 0xDE9DBC), lineWidth: 1.8))
                .frame(width: size * 0.62, height: size * 0.42)
                .offset(y: size * 0.135)

            // lighter top face
            RoundedRectangle(cornerRadius: size * 0.17)
                .fill(Color(hex: 0xFBDFEC))
                .overlay(RoundedRectangle(cornerRadius: size * 0.17).stroke(Color(hex: 0xDE9DBC), lineWidth: 1.4))
                .frame(width: size * 0.62, height: size * 0.16)
                .offset(y: size * 0.005)

            // keyhole
            VStack(spacing: -1) {
                Circle()
                    .fill(Color(hex: 0xF0A0C6))
                    .overlay(Circle().stroke(Color(hex: 0xD97BAE), lineWidth: 1.4))
                    .frame(width: size * 0.11, height: size * 0.11)
                Triangle()
                    .fill(Color(hex: 0xF0A0C6))
                    .overlay(Triangle().stroke(Color(hex: 0xD97BAE), lineWidth: 1.2))
                    .frame(width: size * 0.09, height: size * 0.09)
            }
            .offset(y: size * 0.175)

            // bow at the collar
            HStack(spacing: size * 0.015) {
                Ellipse()
                    .fill(Color(hex: 0xF0A0C6))
                    .overlay(Ellipse().stroke(Color(hex: 0xD97BAE), lineWidth: 1.3))
                    .frame(width: size * 0.14, height: size * 0.095)
                    .rotationEffect(.degrees(-14))
                RoundedRectangle(cornerRadius: size * 0.03)
                    .fill(Color(hex: 0xF5B8D4))
                    .overlay(RoundedRectangle(cornerRadius: size * 0.03).stroke(Color(hex: 0xD97BAE), lineWidth: 1.3))
                    .frame(width: size * 0.085, height: size * 0.085)
                Ellipse()
                    .fill(Color(hex: 0xF0A0C6))
                    .overlay(Ellipse().stroke(Color(hex: 0xD97BAE), lineWidth: 1.3))
                    .frame(width: size * 0.14, height: size * 0.095)
                    .rotationEffect(.degrees(14))
            }
            .offset(y: -size * 0.055)

            Sparkle(color: Color(hex: 0xF3D27E), animated: animated, delay: 0)
                .frame(width: size * 0.14, height: size * 0.14)
                .offset(x: size * 0.4, y: -size * 0.02)
            Sparkle(color: Color(hex: 0xD9CDF4), animated: animated, delay: 0.9)
                .frame(width: size * 0.11, height: size * 0.11)
                .offset(x: -size * 0.4, y: -size * 0.28)
            Sparkle(color: Color(hex: 0xF3D27E), animated: animated, delay: 1.6)
                .frame(width: size * 0.08, height: size * 0.08)
                .offset(x: size * 0.33, y: size * 0.34)
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(animated ? (sway ? 3 : -3) : 0), anchor: .top)
        .onAppear {
            guard animated else { return }
            withAnimation(.easeInOut(duration: 1.7).repeatForever(autoreverses: true)) {
                sway = true
            }
        }
    }
}

private struct ShacklePath: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        p.move(to: CGPoint(x: w * 0.31, y: h * 0.5))
        p.addLine(to: CGPoint(x: w * 0.31, y: h * 0.34))
        p.addArc(
            center: CGPoint(x: w * 0.5, y: h * 0.34),
            radius: w * 0.19,
            startAngle: .degrees(180),
            endAngle: .degrees(0),
            clockwise: false
        )
        p.addLine(to: CGPoint(x: w * 0.69, y: h * 0.5))
        return p
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct Sparkle: View {
    var color: Color
    var animated: Bool
    var delay: Double

    @State private var on = false

    var body: some View {
        SparkleShape()
            .fill(color)
            .scaleEffect(animated ? (on ? 1.1 : 0.75) : 1)
            .opacity(animated ? (on ? 1 : 0.3) : 1)
            .onAppear {
                guard animated else { return }
                withAnimation(.easeInOut(duration: 1.3).repeatForever(autoreverses: true).delay(delay)) {
                    on = true
                }
            }
    }
}

struct SparkleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        p.move(to: CGPoint(x: w * 0.5, y: 0))
        p.addQuadCurve(to: CGPoint(x: w, y: h * 0.5), control: CGPoint(x: w * 0.62, y: h * 0.38))
        p.addQuadCurve(to: CGPoint(x: w * 0.5, y: h), control: CGPoint(x: w * 0.62, y: h * 0.62))
        p.addQuadCurve(to: CGPoint(x: 0, y: h * 0.5), control: CGPoint(x: w * 0.38, y: h * 0.62))
        p.addQuadCurve(to: CGPoint(x: w * 0.5, y: 0), control: CGPoint(x: w * 0.38, y: h * 0.38))
        p.closeSubpath()
        return p
    }
}

// Pocketbook's polka-dot paper as a full-screen backdrop.
struct PaperBackground: View {
    var body: some View {
        Pal.paper
            .overlay(
                Canvas { ctx, sz in
                    let step: CGFloat = 26
                    var y: CGFloat = 6
                    while y < sz.height {
                        var x: CGFloat = 6
                        while x < sz.width {
                            ctx.fill(
                                Path(ellipseIn: CGRect(x: x, y: y, width: 2.2, height: 2.2)),
                                with: .color(Pal.paperDot)
                            )
                            x += step
                        }
                        y += step
                    }
                }
            )
            .ignoresSafeArea()
    }
}
