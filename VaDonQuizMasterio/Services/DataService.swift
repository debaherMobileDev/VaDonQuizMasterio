//
//  DataService.swift
//  VaDon QuizMasterio
//

import Foundation
import SwiftUI

class DataService {
    static let shared = DataService()
    
    private let userProfileKey = "userProfile"
    private let hasCompletedOnboardingKey = "hasCompletedOnboarding"
    
    private init() {}
    
    // MARK: - User Profile Management
    
    func getUserProfile() -> UserProfile {
        if let data = UserDefaults.standard.data(forKey: userProfileKey),
           let profile = try? JSONDecoder().decode(UserProfile.self, from: data) {
            return profile
        }
        return UserProfile()
    }
    
    func saveUserProfile(_ profile: UserProfile) {
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: userProfileKey)
        }
    }
    
    func updateUserProfile(score: Int, quizzesTaken: Int, correctAnswers: Int) {
        var profile = getUserProfile()
        profile.score += score
        profile.totalQuizzesTaken += quizzesTaken
        profile.correctAnswers += correctAnswers
        
        // Check for achievements
        checkAndUnlockAchievements(profile: &profile)
        
        saveUserProfile(profile)
    }
    
    func resetUserProfile() {
        let newProfile = UserProfile()
        saveUserProfile(newProfile)
        UserDefaults.standard.set(false, forKey: hasCompletedOnboardingKey)
    }
    
    private func checkAndUnlockAchievements(profile: inout UserProfile) {
        // First Quiz
        if profile.totalQuizzesTaken == 1 && !profile.achievements.contains(where: { $0.title == "First Steps" }) {
            profile.achievements.append(Achievement(title: "First Steps", description: "Complete your first quiz", iconName: "star.fill"))
        }
        
        // 10 Quizzes
        if profile.totalQuizzesTaken >= 10 && !profile.achievements.contains(where: { $0.title == "Quiz Enthusiast" }) {
            profile.achievements.append(Achievement(title: "Quiz Enthusiast", description: "Complete 10 quizzes", iconName: "flame.fill"))
        }
        
        // 1000 points
        if profile.score >= 1000 && !profile.achievements.contains(where: { $0.title == "Point Master" }) {
            profile.achievements.append(Achievement(title: "Point Master", description: "Score 1000 points", iconName: "trophy.fill"))
        }
        
        // Perfect quiz
        if profile.correctAnswers % 10 == 0 && profile.totalQuizzesTaken > 0 && !profile.achievements.contains(where: { $0.title == "Perfect Score" }) {
            profile.achievements.append(Achievement(title: "Perfect Score", description: "Get all answers correct in a quiz", iconName: "checkmark.seal.fill"))
        }
    }
    
    // MARK: - Quiz Data
    
    func getQuestions(for category: QuizCategory, difficulty: Question.Difficulty? = nil) -> [Question] {
        let allQuestions = getAllQuestions()
        var filtered = allQuestions.filter { $0.category == category }
        
        if let difficulty = difficulty {
            filtered = filtered.filter { $0.difficulty == difficulty }
        }
        
        return Array(filtered.shuffled().prefix(10))
    }
    
    func getDailyChallengeQuestions() -> [Question] {
        let allQuestions = getAllQuestions()
        // Use today's date as seed for consistent daily challenge
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let seed = today.timeIntervalSince1970
        
        var generator = SeededRandomNumberGenerator(seed: UInt64(seed))
        return Array(allQuestions.shuffled(using: &generator).prefix(10))
    }
    
    func updateDailyChallenge() {
        var profile = getUserProfile()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        if let lastDate = profile.lastDailyChallengeDate {
            let lastChallengeDay = calendar.startOfDay(for: lastDate)
            let daysDifference = calendar.dateComponents([.day], from: lastChallengeDay, to: today).day ?? 0
            
            if daysDifference == 1 {
                profile.dailyChallengeStreak += 1
            } else if daysDifference > 1 {
                profile.dailyChallengeStreak = 1
            }
        } else {
            profile.dailyChallengeStreak = 1
        }
        
        profile.lastDailyChallengeDate = today
        saveUserProfile(profile)
    }
    
    // MARK: - Sample Quiz Data
    
    private func getAllQuestions() -> [Question] {
        return [
            // Technology Questions
            Question(questionText: "What does CPU stand for?", 
                    options: ["Central Processing Unit", "Computer Personal Unit", "Central Program Utility", "Computer Processing Utility"], 
                    correctAnswer: 0, category: .technology, difficulty: .easy),
            
            Question(questionText: "Which programming language is known as the 'mother of all languages'?", 
                    options: ["Python", "C", "Java", "Assembly"], 
                    correctAnswer: 1, category: .technology, difficulty: .medium),
            
            Question(questionText: "What year was the first iPhone released?", 
                    options: ["2005", "2006", "2007", "2008"], 
                    correctAnswer: 2, category: .technology, difficulty: .easy),
            
            Question(questionText: "What does GPU stand for?", 
                    options: ["General Processing Unit", "Graphics Processing Unit", "Global Processing Utility", "Graphical Program Unit"], 
                    correctAnswer: 1, category: .technology, difficulty: .easy),
            
            Question(questionText: "Which company developed the Swift programming language?", 
                    options: ["Google", "Microsoft", "Apple", "Facebook"], 
                    correctAnswer: 2, category: .technology, difficulty: .medium),
            
            // Science Questions
            Question(questionText: "What is the chemical symbol for gold?", 
                    options: ["Go", "Gd", "Au", "Ag"], 
                    correctAnswer: 2, category: .science, difficulty: .easy),
            
            Question(questionText: "How many planets are in our solar system?", 
                    options: ["7", "8", "9", "10"], 
                    correctAnswer: 1, category: .science, difficulty: .easy),
            
            Question(questionText: "What is the speed of light in vacuum?", 
                    options: ["299,792,458 m/s", "300,000,000 m/s", "299,000,000 m/s", "298,792,458 m/s"], 
                    correctAnswer: 0, category: .science, difficulty: .hard),
            
            Question(questionText: "What is the powerhouse of the cell?", 
                    options: ["Nucleus", "Ribosome", "Mitochondria", "Chloroplast"], 
                    correctAnswer: 2, category: .science, difficulty: .easy),
            
            Question(questionText: "What is the atomic number of carbon?", 
                    options: ["4", "6", "8", "12"], 
                    correctAnswer: 1, category: .science, difficulty: .medium),
            
            // History Questions
            Question(questionText: "In which year did World War II end?", 
                    options: ["1943", "1944", "1945", "1946"], 
                    correctAnswer: 2, category: .history, difficulty: .easy),
            
            Question(questionText: "Who was the first President of the United States?", 
                    options: ["Thomas Jefferson", "John Adams", "George Washington", "Benjamin Franklin"], 
                    correctAnswer: 2, category: .history, difficulty: .easy),
            
            Question(questionText: "What year did the Berlin Wall fall?", 
                    options: ["1987", "1988", "1989", "1990"], 
                    correctAnswer: 2, category: .history, difficulty: .medium),
            
            Question(questionText: "Which ancient wonder of the world still stands today?", 
                    options: ["Hanging Gardens of Babylon", "Colossus of Rhodes", "Great Pyramid of Giza", "Lighthouse of Alexandria"], 
                    correctAnswer: 2, category: .history, difficulty: .medium),
            
            Question(questionText: "What was the name of the first artificial satellite?", 
                    options: ["Explorer 1", "Sputnik 1", "Vanguard 1", "Apollo 1"], 
                    correctAnswer: 1, category: .history, difficulty: .hard),
            
            // Entertainment Questions
            Question(questionText: "Which movie won the Oscar for Best Picture in 2020?", 
                    options: ["1917", "Joker", "Parasite", "Once Upon a Time in Hollywood"], 
                    correctAnswer: 2, category: .entertainment, difficulty: .medium),
            
            Question(questionText: "Who played Iron Man in the Marvel Cinematic Universe?", 
                    options: ["Chris Evans", "Robert Downey Jr.", "Chris Hemsworth", "Mark Ruffalo"], 
                    correctAnswer: 1, category: .entertainment, difficulty: .easy),
            
            Question(questionText: "What is the highest-grossing film of all time (not adjusted for inflation)?", 
                    options: ["Titanic", "Avatar", "Avengers: Endgame", "Star Wars: The Force Awakens"], 
                    correctAnswer: 1, category: .entertainment, difficulty: .medium),
            
            Question(questionText: "Which streaming service is known for 'Stranger Things'?", 
                    options: ["Hulu", "Amazon Prime", "Netflix", "Disney+"], 
                    correctAnswer: 2, category: .entertainment, difficulty: .easy),
            
            Question(questionText: "Who directed 'The Dark Knight' trilogy?", 
                    options: ["Zack Snyder", "Christopher Nolan", "James Cameron", "Steven Spielberg"], 
                    correctAnswer: 1, category: .entertainment, difficulty: .medium),
            
            // Sports Questions
            Question(questionText: "How many players are on a soccer team on the field?", 
                    options: ["9", "10", "11", "12"], 
                    correctAnswer: 2, category: .sports, difficulty: .easy),
            
            Question(questionText: "Which country has won the most FIFA World Cups?", 
                    options: ["Germany", "Argentina", "Brazil", "Italy"], 
                    correctAnswer: 2, category: .sports, difficulty: .medium),
            
            Question(questionText: "What is the diameter of a basketball hoop in inches?", 
                    options: ["16", "18", "20", "22"], 
                    correctAnswer: 1, category: .sports, difficulty: .hard),
            
            Question(questionText: "In which sport would you perform a 'slam dunk'?", 
                    options: ["Volleyball", "Basketball", "Tennis", "Baseball"], 
                    correctAnswer: 1, category: .sports, difficulty: .easy),
            
            Question(questionText: "How many Grand Slam tournaments are there in tennis per year?", 
                    options: ["2", "3", "4", "5"], 
                    correctAnswer: 2, category: .sports, difficulty: .medium),
            
            // General Knowledge Questions
            Question(questionText: "What is the capital of France?", 
                    options: ["London", "Berlin", "Paris", "Madrid"], 
                    correctAnswer: 2, category: .general, difficulty: .easy),
            
            Question(questionText: "How many continents are there?", 
                    options: ["5", "6", "7", "8"], 
                    correctAnswer: 2, category: .general, difficulty: .easy),
            
            Question(questionText: "What is the largest ocean on Earth?", 
                    options: ["Atlantic Ocean", "Indian Ocean", "Pacific Ocean", "Arctic Ocean"], 
                    correctAnswer: 2, category: .general, difficulty: .easy),
            
            Question(questionText: "Which country is known as the Land of the Rising Sun?", 
                    options: ["China", "South Korea", "Japan", "Thailand"], 
                    correctAnswer: 2, category: .general, difficulty: .medium),
            
            Question(questionText: "What is the smallest country in the world?", 
                    options: ["Monaco", "Vatican City", "San Marino", "Liechtenstein"], 
                    correctAnswer: 1, category: .general, difficulty: .hard),
        ]
    }
}

// Helper for seeded random number generation
struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64
    
    init(seed: UInt64) {
        state = seed
    }
    
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}
