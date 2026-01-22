//
//  Question.swift
//  VaDon QuizMasterio
//

import Foundation

struct Question: Identifiable, Codable {
    let id: UUID
    let questionText: String
    let options: [String]
    let correctAnswer: Int
    let category: QuizCategory
    let difficulty: Difficulty
    
    enum Difficulty: String, Codable {
        case easy = "Easy"
        case medium = "Medium"
        case hard = "Hard"
    }
    
    init(id: UUID = UUID(), questionText: String, options: [String], correctAnswer: Int, category: QuizCategory, difficulty: Difficulty = .medium) {
        self.id = id
        self.questionText = questionText
        self.options = options
        self.correctAnswer = correctAnswer
        self.category = category
        self.difficulty = difficulty
    }
}

enum QuizCategory: String, Codable, CaseIterable, Identifiable {
    case technology = "Technology"
    case science = "Science"
    case history = "History"
    case entertainment = "Entertainment"
    case sports = "Sports"
    case general = "General Knowledge"
    
    var id: String { self.rawValue }
    
    var iconName: String {
        switch self {
        case .technology: return "cpu"
        case .science: return "atom"
        case .history: return "book.closed"
        case .entertainment: return "film"
        case .sports: return "sportscourt"
        case .general: return "brain.head.profile"
        }
    }
}
