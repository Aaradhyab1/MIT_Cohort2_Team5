import Foundation

/* A "sound friend": the character a vowel is practised with, e.g. Plane says "aaa".
Pairing a sound with a picture is how therapists teach first sounds (the "Learning to
Listen" sounds). Later sessions can rotate friends or fade the picture so the child
doesn't tie a vowel to one object. */

struct SoundFriend: Identifiable, Hashable {
    let id: String
    
    let name: String /// "Plane"
    
    let vowel: String /// How the sound is written on screen: "aaa".
    
    let ipa: String /// IPA the voice reads, so it says the sound, not a letter name.
    
    let goalName: String /// Where the friend travels to: "the cloud".
    
    let goalLine: String /// Finished line on the Hooray screen.

    // Artwork. Each name shows a dashed placeholder until the asset is added.
    
    let meetImage: String /// Large picture on the Meet screen.
    
    let travelImage: String /// Small picture that moves along the path.
    
    let goalImage: String /// The destination at the end of the path.
    
    let celebrateImage: String? /// Optional picture for the Hooray screen; the path is shown when nil.

    /// True for vowels: the try must also match the vowel. Other sounds only need a clear
    /// voice (loud and long enough).
    var usesVowelCheck = true

    /// Plain-text spelling the voice reads instead of the IPA ("ah" for "aaa").
    /// Vowels use it because on a real iPhone the IPA vowel was spoken twice
    /// ("aaa… aaa"), while plain text is always spoken once.
    var spoken: String? = nil
}
