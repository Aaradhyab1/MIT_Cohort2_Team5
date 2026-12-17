// SwiftUI: builds this file's views and layout.
import SwiftUI
// AVFoundation: audio and speech, via AVPlayerLayer, AVQueuePlayer and AVPlayerLooper.
import AVFoundation
// UIKit: for UIView, UIColor and UIViewRepresentable.
import UIKit

// Plays a short bundled video on a silent loop, e.g. animated hero art.
struct EchoLoopingVideo: View {
    let videoName: String
    let fallbackImage: String

    var body: some View {
        ZStack {
            EchoAssetImage(name: fallbackImage)
            if let url = Bundle.main.url(forResource: videoName, withExtension: "mp4") {
                LoopingPlayerView(url: url)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// Wraps a UIKit player layer, since SwiftUI's VideoPlayer shows controls.
private struct LoopingPlayerView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> PlayerLayerView {
        let view = PlayerLayerView()
        view.play(url)
        return view
    }

    func updateUIView(_ uiView: PlayerLayerView, context: Context) {}

    static func dismantleUIView(_ uiView: PlayerLayerView, coordinator: ()) {
        uiView.stop()
    }
}

// UIView whose layer is the video player layer.
private final class PlayerLayerView: UIView {
    private let player = AVQueuePlayer()
    private var looper: AVPlayerLooper?

    override class var layerClass: AnyClass { AVPlayerLayer.self }

    private var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }

    func play(_ url: URL) {
        backgroundColor = .clear
        playerLayer.backgroundColor = UIColor.clear.cgColor
        playerLayer.videoGravity = .resizeAspect
        playerLayer.player = player
        player.isMuted = true
        player.preventsDisplaySleepDuringVideoPlayback = false
        looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
        player.play()
    }

    func stop() {
        player.pause()
        looper = nil
    }
}
