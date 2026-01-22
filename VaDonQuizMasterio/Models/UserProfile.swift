//
//  UserProfile.swift
//  VaDon QuizMasterio
//

import Foundation
import SwiftUI

struct UserProfile: Codable {
    var username: String
    var score: Int
    var totalQuizzesTaken: Int
    var correctAnswers: Int
    var avatarStyle: AvatarStyle
    var preferences: UserPreferences
    var dailyChallengeStreak: Int
    var lastDailyChallengeDate: Date?
    var achievements: [Achievement]
    
    init(username: String = "QuizMaster", score: Int = 0, totalQuizzesTaken: Int = 0, correctAnswers: Int = 0, avatarStyle: AvatarStyle = .robot, preferences: UserPreferences = UserPreferences()) {
        self.username = username
        self.score = score
        self.totalQuizzesTaken = totalQuizzesTaken
        self.correctAnswers = correctAnswers
        self.avatarStyle = avatarStyle
        self.preferences = preferences
        self.dailyChallengeStreak = 0
        self.lastDailyChallengeDate = nil
        self.achievements = []
    }
    
    var accuracy: Double {
        guard totalQuizzesTaken > 0 else { return 0 }
        let totalQuestions = totalQuizzesTaken * 10 // Assuming 10 questions per quiz
        return totalQuestions > 0 ? Double(correctAnswers) / Double(totalQuestions) * 100 : 0
    }
}

struct UserPreferences: Codable {
    var soundEnabled: Bool = true
    var notificationsEnabled: Bool = true
    var hapticFeedbackEnabled: Bool = true
    var darkModeEnabled: Bool = true
    
    init(soundEnabled: Bool = true, notificationsEnabled: Bool = true, hapticFeedbackEnabled: Bool = true, darkModeEnabled: Bool = true) {
        self.soundEnabled = soundEnabled
        self.notificationsEnabled = notificationsEnabled
        self.hapticFeedbackEnabled = hapticFeedbackEnabled
        self.darkModeEnabled = darkModeEnabled
    }
}

enum AvatarStyle: String, Codable, CaseIterable {
    case robot = "Robot"
    case astronaut = "Astronaut"
    case scientist = "Scientist"
    case athlete = "Athlete"
    case scholar = "Scholar"
    case explorer = "Explorer"
    
    var emoji: String {
        switch self {
        case .robot: return "🤖"
        case .astronaut: return "👨‍🚀"
        case .scientist: return "🧑‍🔬"
        case .athlete: return "🏃"
        case .scholar: return "🧑‍🎓"
        case .explorer: return "🧭"
        }
    }
}

struct Achievement: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let iconName: String
    let unlockedDate: Date
    
    init(id: UUID = UUID(), title: String, description: String, iconName: String, unlockedDate: Date = Date()) {
        self.id = id
        self.title = title
        self.description = description
        self.iconName = iconName
        self.unlockedDate = unlockedDate
    }
}
