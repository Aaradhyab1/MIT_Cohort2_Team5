// Foundation: Apple's base library of common types and utilities.
import Foundation

// Friends for the other Sounds exercises: consonants, syllables and patterns.
extension SoundFriend {
    static let consonantFriends: [SoundFriend] = [
        SoundFriend(
            id: "cow", name: "Cow", vowel: "mmm", ipa: "mː",
            goalName: "the barn", goalLine: "Cow walked all the way\nto the barn!",
            meetImage: "img_sound_cow", travelImage: "img_sound_cow",
            goalImage: "img_sound_goal_barn", celebrateImage: nil, usesVowelCheck: false
        ),
        SoundFriend(
            id: "snake", name: "Snake", vowel: "sss", ipa: "sː",
            goalName: "the rock", goalLine: "Snake slid all the way\nto the rock!",
            meetImage: "img_sound_snake", travelImage: "img_sound_snake",
            goalImage: "img_sound_goal_rock", celebrateImage: nil, usesVowelCheck: false
        ),
        SoundFriend(
            id: "bee", name: "Bee", vowel: "zzz", ipa: "zː",
            goalName: "the flower", goalLine: "Bee buzzed all the way\nto the flower!",
            meetImage: "img_sound_bee", travelImage: "img_sound_bee",
            goalImage: "img_sound_goal_flower", celebrateImage: nil, usesVowelCheck: false
        ),
    ]

    static let syllableFriends: [SoundFriend] = [
        SoundFriend(
            id: "sheep", name: "Sheep", vowel: "baa", ipa: "",
            goalName: "the meadow", goalLine: "Sheep skipped all the way\nto the meadow!",
            meetImage: "img_sound_sheep", travelImage: "img_sound_sheep",
            goalImage: "img_sound_goal_meadow", celebrateImage: nil, usesVowelCheck: false
        ),
        SoundFriend(
            id: "train", name: "Train", vowel: "choo", ipa: "",
            goalName: "the station", goalLine: "Train chugged all the way\nto the station!",
            meetImage: "img_sound_train", travelImage: "img_sound_train",
            goalImage: "img_sound_goal_station", celebrateImage: nil, usesVowelCheck: false
        ),
        SoundFriend(
            id: "dove", name: "Dove", vowel: "coo", ipa: "",
            goalName: "the nest", goalLine: "Dove flew all the way\nto the nest!",
            meetImage: "img_sound_dove", travelImage: "img_sound_dove",
            goalImage: "img_sound_goal_nest", celebrateImage: nil, usesVowelCheck: false
        ),
    ]

    static let patternFriends: [SoundFriend] = [
        SoundFriend(
            id: "frog", name: "Frog", vowel: "ribbit ribbit", ipa: "",
            goalName: "the lily pad", goalLine: "Frog hopped all the way\nto the lily pad!",
            meetImage: "img_sound_frog", travelImage: "img_sound_frog",
            goalImage: "img_sound_goal_lilypad", celebrateImage: nil, usesVowelCheck: false
        ),
        SoundFriend(
            id: "horse", name: "Horse", vowel: "clip clop", ipa: "",
            goalName: "the stable", goalLine: "Horse trotted all the way\nto the stable!",
            meetImage: "img_sound_horse", travelImage: "img_sound_horse",
            goalImage: "img_sound_goal_stable", celebrateImage: nil, usesVowelCheck: false
        ),
        SoundFriend(
            id: "car", name: "Car", vowel: "beep beep", ipa: "",
            goalName: "the garage", goalLine: "Car drove all the way\nto the garage!",
            meetImage: "img_sound_car", travelImage: "img_sound_car",
            goalImage: "img_sound_goal_garage", celebrateImage: nil, usesVowelCheck: false
        ),
    ]

    // Picks the friends for an exercise id, falling back to the vowels.
    static func friends(for exerciseId: String) -> [SoundFriend] {
        switch exerciseId {
        case "sounds.consonant": consonantFriends
        case "sounds.syllable": syllableFriends
        case "sounds.speech-sound-pattern": patternFriends
        default: vowelFriends
        }
    }
}
