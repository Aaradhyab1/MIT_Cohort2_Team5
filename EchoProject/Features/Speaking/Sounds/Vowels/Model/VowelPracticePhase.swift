import Foundation

// Every state of the sound-friend practice, from meeting a friend to finishing.
enum VowelPracticePhase: Equatable {
    
    case meet
    
    case playing
    
    case ready
    
    case listening
    
    case tryAgain
    
    case reachedGoal
    
    case micDenied
    
    case finished
}
