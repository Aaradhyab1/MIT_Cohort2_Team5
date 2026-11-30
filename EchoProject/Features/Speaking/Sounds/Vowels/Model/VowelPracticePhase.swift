import Foundation

/// Every state of the Vowel sounds practice (Figma: speech_temp › 14 · Speech — Sounds flow v2).
enum VowelPracticePhase: Equatable {
    
    case meet /// "Meet Plane", play button.
    
    case playing /// Echo is saying the sound.
    
    case ready /// Mic ready; the friend waits at its current stop.
    
    case listening /// Recording one try.
    
    case tryAgain /// The last try didn't count. The next stop shows a gentle "Try this one again".
    
    case reachedGoal /// Three good tries: the friend reached its goal.
    
    case micDenied /// Microphone permission was refused.
    
    case finished /// "You met 3 sound friends!"
}
