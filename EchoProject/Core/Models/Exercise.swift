// Foundation: Apple's base library of common types and utilities.
import Foundation

// Which game template plays an exercise; one View and ViewModel per type.
enum ExerciseType: String, Codable, Hashable, CaseIterable {
    case listenAndRespond
    case oddOneOut
    case pictureChoice
    case storyPlayer
    case ordering
    case matching

    case listenAndRecord
    case readAlong
    case conversation

    var track: Track {
        switch self {
        case .listenAndRespond, .oddOneOut, .pictureChoice, .storyPlayer, .ordering, .matching:
            return .listening
        case .listenAndRecord, .readAlong, .conversation:
            return .speaking
        }
    }
}

// One exercise in a level: its game type, card title and art, and the items it plays.
struct Exercise: Codable, Identifiable, Hashable {
    let id: String
    let levelId: String
    let type: ExerciseType
    let title: String
    let summary: String
    let collection: String?
    let durationMinutes: Int
    let illustration: String
    let repetitions: Int
    let items: [ExerciseItem]

    init(
        id: String,
        levelId: String,
        type: ExerciseType,
        title: String,
        summary: String,
        collection: String? = nil,
        durationMinutes: Int = 5,
        illustration: String,
        repetitions: Int = 10,
        items: [ExerciseItem]
    ) {
        self.id = id
        self.levelId = levelId
        self.type = type
        self.title = title
        self.summary = summary
        self.collection = collection
        self.durationMinutes = durationMinutes
        self.illustration = illustration
        self.repetitions = repetitions
        self.items = items
    }
}

// One question, sound, word, story page or conversation turn inside an exercise.
struct ExerciseItem: Codable, Identifiable, Hashable {
    let id: String
    let prompt: String?
    let audio: String?
    let image: String?
    let text: String?
    let speaker: EchoCharacter?
    let options: [Option]?
    let correctOptionId: String?
    let hint: String?
    let acceptedAnswers: [String]?

    init(
        id: String,
        prompt: String? = nil,
        audio: String? = nil,
        image: String? = nil,
        text: String? = nil,
        speaker: EchoCharacter? = nil,
        options: [Option]? = nil,
        correctOptionId: String? = nil,
        hint: String? = nil,
        acceptedAnswers: [String]? = nil
    ) {
        self.id = id
        self.prompt = prompt
        self.audio = audio
        self.image = image
        self.text = text
        self.speaker = speaker
        self.options = options
        self.correctOptionId = correctOptionId
        self.hint = hint
        self.acceptedAnswers = acceptedAnswers
    }
}

// One answer choice inside an item, with its picture, sound or speaker.
struct Option: Codable, Identifiable, Hashable {
    let id: String
    let label: String
    let image: String?
    let audio: String?
    let speaker: EchoCharacter?
    let pronunciation: String?

    init(id: String, label: String, image: String? = nil, audio: String? = nil, speaker: EchoCharacter? = nil,
         pronunciation: String? = nil) {
        self.id = id
        self.label = label
        self.image = image
        self.audio = audio
        self.speaker = speaker
        self.pronunciation = pronunciation
    }
}
