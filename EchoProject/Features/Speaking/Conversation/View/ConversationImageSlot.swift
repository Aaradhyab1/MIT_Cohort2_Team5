// SwiftUI: builds this file's views and layout.
import SwiftUI
// UIKit: UIImage(named:), to check whether an artwork asset exists yet.
import UIKit

// Shows an asset by name, or keeps the space empty until that picture is added.
struct ConversationImageSlot: View {
    let imageName: String?

    var body: some View {
        if let imageName, UIImage(named: imageName) != nil {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .accessibilityHidden(true)
        } else {
            Color.clear
        }
    }
}

#Preview {
    ConversationImageSlot(imageName: "img_conversation_shopkeeper")
        .frame(width: 300, height: 300)
        .border(.gray)
}
