// SwiftUI: builds this file's views and layout.
import SwiftUI

// Echo the elephant artwork for the home hero card.
struct EchoHeroArt: View {
    var body: some View {
        EchoAssetImage(name: "img_echo_art")
            .frame(width: 276, height: 175)
            .padding(.top, -4)
    }
}
