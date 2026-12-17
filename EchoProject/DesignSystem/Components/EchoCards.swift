// SwiftUI: builds this file's views and layout.
import SwiftUI

// Exercise card in libraries: art, title, a meta line and an optional tag; tapping it runs its action.
struct EchoExerciseCard: View {
    let title: String
    let meta: String
    let imageName: String
    var artworkOpacity: Double = 1
    var tag: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: EchoSpacing.s) {
                EchoArtwork(imageName: imageName, cornerRadius: EchoRadius.thumbnailSmall)
                    .opacity(artworkOpacity)
                    .frame(height: 104)
                    .overlay(alignment: .topLeading) {
                        if let tag {
                            Text(tag)
                                .echoFont(.caption, .semibold)
                                .foregroundStyle(EchoColor.textPrimary)
                                .lineLimit(1)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(EchoColor.pillSurface, in: .capsule)
                                .padding(6)
                        }
                    }
                Text(title)
                    .echoFont(.supporting, .semibold)
                    .foregroundStyle(EchoColor.textPrimary)
                    .lineLimit(1)
                Text(meta)
                    .echoFont(.caption)
                    .foregroundStyle(EchoColor.textSecondary)
                    .lineLimit(1)
            }
            .padding(EdgeInsets(top: 10, leading: 10, bottom: 12, trailing: 10))
            .frame(width: 160, alignment: .leading)
            .echoCard()
        }
        .buttonStyle(.plain)
    }
}

// Greyed card for a level that is not unlocked yet.
struct EchoLockedCard: View {
    let eyebrow: String
    let title: String
    let detail: String
    let imageName: String

    var body: some View {
        HStack(spacing: 14) {
            EchoArtwork(imageName: imageName, cornerRadius: EchoRadius.thumbnail)
                .frame(width: 72, height: 72)
                .saturation(0)
            VStack(alignment: .leading, spacing: EchoSpacing.xs) {
                Text(eyebrow.uppercased())
                    .echoFont(.caption, .semibold)
                    .foregroundStyle(EchoColor.textLocked)
                Text(title)
                    .echoFont(.body, .semibold)
                    .foregroundStyle(EchoColor.textLockedStrong)
                Text(detail)
                    .echoFont(.supporting)
                    .foregroundStyle(EchoColor.textLocked)
            }
            Spacer(minLength: 0)
        }
        .padding(EchoSpacing.m)
        .padding(.trailing, 32)
        .frame(maxWidth: .infinity)
        .background(EchoColor.lockedSurface, in: .rect(cornerRadius: EchoRadius.cardLarge))
        .overlay(alignment: .topTrailing) {
            Image(systemName: "lock.fill")
                .echoFont(.body, .semibold)
                .foregroundStyle(EchoColor.textLocked)
                .padding(EchoSpacing.l)
        }
        .overlay(
            RoundedRectangle(cornerRadius: EchoRadius.cardLarge)
                .stroke(EchoColor.lockedStroke, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityValue("Locked")
    }
}

// Category tile on home: picture, title, detail and a progress bar; the current level is highlighted.
struct EchoCategoryTile: View {
    let title: String
    let detail: String
    let imageName: String
    var progress: Double = 0
    var isCurrent = false
    var artworkOpacity: Double = 1
    let action: () -> Void

    @ScaledMetric(relativeTo: .subheadline) var titleSize: CGFloat = 14

    private static let ringDiameter: CGFloat = 84
    private static let artDiameter: CGFloat = 68
    private static let ringWidth: CGFloat = 4

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .stroke(EchoColor.ringTrack, lineWidth: Self.ringWidth)
                    if progress > 0 {
                        Circle()
                            .trim(from: 0, to: min(progress, 1))
                            .stroke(EchoColor.accent, style: StrokeStyle(lineWidth: Self.ringWidth, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                    }
                    EchoArtwork(imageName: imageName, cornerRadius: Self.artDiameter / 2)
                        .opacity(artworkOpacity)
                        .frame(width: Self.artDiameter, height: Self.artDiameter)
                        .overlay(Circle().stroke(.white, lineWidth: 2))
                }
                .frame(width: Self.ringDiameter, height: Self.ringDiameter)
                Text(title)
                    .font(.system(size: titleSize, weight: .semibold))
                    .foregroundStyle(isCurrent ? EchoColor.accent : EchoColor.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                    .frame(width: Self.ringDiameter + 10)
                    .fixedSize(horizontal: false, vertical: true)
                if !detail.isEmpty {
                    Text(detail)
                        .echoFont(.caption)
                        .foregroundStyle(EchoColor.textSecondary)
                        .lineLimit(1)
                }
            }
            .frame(width: Self.ringDiameter)
        }
        .buttonStyle(.plain)
    }
}

// Artwork clipped to rounded corners, with a soft placeholder fill behind it.
struct EchoArtwork: View {
    let imageName: String
    let cornerRadius: CGFloat

    var body: some View {
        Rectangle()
            .fill(EchoColor.heroSurface)
            .overlay {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
            }
            .clipShape(.rect(cornerRadius: cornerRadius, style: .continuous))
            .accessibilityHidden(true)
    }
}
