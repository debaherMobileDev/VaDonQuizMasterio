//
//  QuizViewModel.swift
//  VaDon QuizMasterio
//

import Foundation
import SwiftUI
import Combine

class QuizViewModel: ObservableObject {
    @Published var currentQuestions: [Question] = []
    @Published var currentQuestionIndex: Int = 0
    @Published var selectedAnswer: Int? = nil
    @Published var showingResult: Bool = false
    @Published var score: Int = 0
    @Published var correctAnswersCount: Int = 0
    @Published var isAnswerCorrect: Bool = false
    @Published var hasAnswered: Bool = false
    @Published var quizCompleted: Bool = false
    @Published var timeRemaining: Int = 30
    @Published var isTimerActive: Bool = false
    
    private var timer: Timer?
    private let dataService = DataService.shared
    
    var currentQuestion: Question? {
        guard currentQuestionIndex < currentQuestions.count else { return nil }
        return currentQuestions[currentQuestionIndex]
    }
    
    var progress: Double {
        guard !currentQuestions.isEmpty else { return 0 }
        return Double(currentQuestionIndex) / Double(currentQuestions.count)
    }
    
    func startQuiz(category: QuizCategory, difficulty: Question.Difficulty? = nil) {
        currentQuestions = dataService.getQuestions(for: category, difficulty: difficulty)
        currentQuestionIndex = 0
        score = 0
        correctAnswersCount = 0
        quizCompleted = false
        hasAnswered = false
        selectedAnswer = nil
        startTimer()
    }
    
    func startDailyChallenge() {
        currentQuestions = dataService.getDailyChallengeQuestions()
        currentQuestionIndex = 0
        score = 0
        correctAnswersCount = 0
        quizCompleted = false
        hasAnswered = false
        selectedAnswer = nil
        startTimer()
    }
    
    func selectAnswer(_ index: Int) {
        guard !hasAnswered, let question = currentQuestion else { return }
        
        selectedAnswer = index
        hasAnswered = true
        isAnswerCorrect = index == question.correctAnswer
        
        if isAnswerCorrect {
            correctAnswersCount += 1
            // Score based on difficulty and time remaining
            let baseScore = question.difficulty == .easy ? 10 : (question.difficulty == .medium ? 20 : 30)
            let timeBonus = timeRemaining > 0 ? (timeRemaining / 5) : 0
            score += baseScore + timeBonus
        }
        
        stopTimer()
        showingResult = true
        
        // Auto advance after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.nextQuestion()
        }
    }
    
    func nextQuestion() {
        showingResult = false
        hasAnswered = false
        selectedAnswer = nil
        
        if currentQuestionIndex < currentQuestions.count - 1 {
            currentQuestionIndex += 1
            startTimer()
        } else {
            completeQuiz()
        }
    }
    
    private func completeQuiz() {
        quizCompleted = true
        stopTimer()
        dataService.updateUserProfile(score: score, quizzesTaken: 1, correctAnswers: correctAnswersCount)
    }
    
    private func startTimer() {
        timeRemaining = 30
        isTimerActive = true
        timer?.invalidate()
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                // Time's up - treat as wrong answer
                if !self.hasAnswered {
                    self.hasAnswered = true
                    self.isAnswerCorrect = false
                    self.showingResult = true
                    self.stopTimer()
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        self.nextQuestion()
                    }
                }
            }
        }
    }
    
    private func stopTimer() {
        isTimerActive = false
        timer?.invalidate()
        timer = nil
    }
    
    func resetQuiz() {
        currentQuestions = []
        currentQuestionIndex = 0
        selectedAnswer = nil
        showingResult = false
        score = 0
        correctAnswersCount = 0
        isAnswerCorrect = false
        hasAnswered = false
        quizCompleted = false
        stopTimer()
    }
    
    deinit {
        stopTimer()
    }
}
