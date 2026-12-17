// Foundation: Apple's base library of common types and utilities.
import Foundation

// A character with one sound to practise, its pictures, goal, and how the voice should say the sound.
struct SoundFriend: Identifiable, Hashable {
    let id: String
    
    let name: String
    
    let vowel: String
    
    let ipa: String
    
    let goalName: String
    
    let goalLine: String

    let meetImage: String
    
    let travelImage: String
    
    let goalImage: String
    
    let celebrateImage: String?

    var usesVowelCheck = true

    var spoken: String? = nil
}
