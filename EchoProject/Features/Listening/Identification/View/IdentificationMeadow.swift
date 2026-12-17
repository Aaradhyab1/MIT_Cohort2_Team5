// SwiftUI: builds this file's views and layout.
import SwiftUI

// Meadow background pieces used by the Identification screens.
struct MeadowCanvas<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        GeometryReader { geo in
            let canvas = IdentificationScene.canvasSize
            let scale = max(geo.size.width / canvas.width, geo.size.height / canvas.height)

            ZStack(alignment: .topLeading) {
                RaisedMeadowBackground()
                content()
            }
            .frame(width: canvas.width, height: canvas.height, alignment: .topLeading)
            .scaleEffect(scale)
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .clipped()
        .ignoresSafeArea()
    }
}

extension View {
    func placed(in rect: CGRect) -> some View {
        frame(width: rect.width, height: rect.height)
            .offset(x: rect.minX, y: rect.minY)
    }
}

// What a picture stands on: a mat, or a soft shadow on the grass.
struct GroundView: View {
    let ground: IdentificationScene.Ground

    var body: some View {
        switch ground {
        case .mat(let rect):
            MatView().placed(in: rect)
        case .shadow(let rect):
            Ellipse()
                .fill(Color(hex: 0x0A2B14, opacity: 0.38))
                .blur(radius: 5)
                .placed(in: rect)
                .accessibilityHidden(true)
        }
    }
}

// The meadow landscape drawn behind the pictures, sized to the design canvas.
struct RaisedMeadowBackground: View {
    private let canvas = IdentificationScene.canvasSize

    var body: some View {
        ZStack(alignment: .topLeading) {
            landscape(width: canvas.width, height: canvas.height)

            landscape(width: 562.8, height: 1223.6)
                .offset(x: -50, y: -347)
                .frame(width: canvas.width, height: canvas.height, alignment: .topLeading)
                .clipped()
                .mask {
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0),
                            .init(color: .clear, location: 0.412),
                            .init(color: .black, location: 0.481),
                            .init(color: .black, location: 0.80),
                            .init(color: .clear, location: 0.845),
                            .init(color: .clear, location: 1)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
        }
        .accessibilityHidden(true)
    }

    private func landscape(width: CGFloat, height: CGFloat) -> some View {
        Image("img_bg_landscape")
            .resizable()
            .scaledToFill()
            .frame(width: width, height: height)
            .clipped()
    }
}

// A soft oval mat drawn under a picture.
struct MatView: View {
    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            ZStack(alignment: .top) {
                Ellipse()
                    .fill(Color(hex: 0xE9CBA6))
                    .frame(width: width - 2, height: 30)
                    .padding(.top, 3)
                Ellipse()
                    .fill(Color(hex: 0xFFF3E0))
                    .frame(width: width - 4, height: 28)
                    .padding(.top, 1)
                Ellipse()
                    .stroke(Color(hex: 0xF4B9A2), style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
                    .frame(width: width - 24, height: 18)
                    .padding(.top, 6)
            }
            .frame(width: width)
        }
        .accessibilityHidden(true)
    }
}

// A coloured outline around a picture, made by drawing it slightly offset behind itself; marks the playing, right or wrong picture.
struct OutlineBehind: View {
    let art: String
    let color: Color

    private let offsets: [CGSize] = [
        CGSize(width: 3, height: 0), CGSize(width: -3, height: 0),
        CGSize(width: 0, height: 3), CGSize(width: 0, height: -3),
        CGSize(width: 2, height: 2), CGSize(width: -2, height: 2),
        CGSize(width: 2, height: -2), CGSize(width: -2, height: -2)
    ]

    var body: some View {
        ZStack {
            ForEach(offsets.indices, id: \.self) { index in
                Image(art)
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .foregroundStyle(color)
                    .offset(offsets[index])
            }
        }
        .transition(.opacity)
        .accessibilityHidden(true)
    }
}
