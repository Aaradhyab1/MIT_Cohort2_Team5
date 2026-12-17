// SwiftUI: builds this file's views and layout.
import SwiftUI

// Standard exercise top bar: custom back button, no tab bar.
extension View {
    func exerciseChrome(showsBack: Bool = true, onBack: @escaping () -> Void) -> some View {
        self
            .navigationBarBackButtonHidden(true)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .tabBar)
            .toolbar {
                if showsBack {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Back", systemImage: "chevron.left", action: onBack)
                    }
                }
            }
    }
}
