//
//  QuizView.swift
//  VaDon QuizMasterio
//

import SwiftUI

struct QuizView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = QuizViewModel()
    
    let category: QuizCategory?
    let isDailyChallenge: Bool
    
    private let backgroundColor = Color(hex: "1D1F30")
    private let accentColor = Color(hex: "FE284A")
    
    init(category: QuizCategory?, isDailyChallenge: Bool = false) {
        self.category = category
        self.isDailyChallenge = isDailyChallenge
    }
    
    var body: some View {
        ZStack {
            backgroundColor.ignoresSafeArea()
            
            if viewModel.quizCompleted {
                ResultsView(
                    score: viewModel.score,
                    correctAnswers: viewModel.correctAnswersCount,
                    totalQuestions: viewModel.currentQuestions.count,
                    category: category,
                    isDailyChallenge: isDailyChallenge
                ) {
                    dismiss()
                }
            } else {
                VStack(spacing: 0) {
                    // Header
                    headerSection
                    
                    // Progress Bar
                    ProgressView(value: viewModel.progress)
                        .progressViewStyle(LinearProgressViewStyle(tint: accentColor))
                        .scaleEffect(x: 1, y: 2, anchor: .center)
                        .padding(.horizontal)
                    
                    ScrollView {
                        VStack(spacing: 30) {
                            // Timer
                            timerSection
                            
                            // Question
                            if let question = viewModel.currentQuestion {
                                questionSection(question: question)
                            }
                        }
                        .padding()
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            if isDailyChallenge {
                viewModel.startDailyChallenge()
                DataService.shared.updateDailyChallenge()
            } else if let category = category {
                viewModel.startQuiz(category: category)
            }
        }
    }
    
    private var headerSection: some View {
        HStack {
            Button(action: {
                dismiss()
            }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            VStack {
                Text(isDailyChallenge ? "Daily Challenge" : (category?.rawValue ?? "Quiz"))
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Text("Question \(viewModel.currentQuestionIndex + 1)/\(viewModel.currentQuestions.count)")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text("\(viewModel.score)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(accentColor)
                
                Text("points")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
        }
        .padding()
    }
    
    private var timerSection: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.1), lineWidth: 8)
                .frame(width: 80, height: 80)
            
            Circle()
                .trim(from: 0, to: CGFloat(viewModel.timeRemaining) / 30.0)
                .stroke(
                    viewModel.timeRemaining > 10 ? accentColor : Color.orange,
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .frame(width: 80, height: 80)
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: viewModel.timeRemaining)
            
            Text("\(viewModel.timeRemaining)")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)
        }
    }
    
    private func questionSection(question: Question) -> some View {
        VStack(spacing: 25) {
            // Difficulty Badge
            HStack {
                Image(systemName: "star.fill")
                    .foregroundColor(difficultyColor(question.difficulty))
                Text(question.difficulty.rawValue)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(difficultyColor(question.difficulty))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(difficultyColor(question.difficulty).opacity(0.2))
            .cornerRadius(20)
            
            // Question Text
            Text(question.questionText)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
                .fixedSize(horizontal: false, vertical: true)
            
            // Options
            VStack(spacing: 15) {
                ForEach(0..<question.options.count, id: \.self) { index in
                    OptionButton(
                        text: question.options[index],
                        index: index,
                        isSelected: viewModel.selectedAnswer == index,
                        isCorrect: index == question.correctAnswer,
                        showResult: viewModel.showingResult,
                        accentColor: accentColor
                    ) {
                        viewModel.selectAnswer(index)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
    
    private func difficultyColor(_ difficulty: Question.Difficulty) -> Color {
        switch difficulty {
        case .easy: return .green
        case .medium: return .orange
        case .hard: return .red
        }
    }
}

struct OptionButton: View {
    let text: String
    let index: Int
    let isSelected: Bool
    let isCorrect: Bool
    let showResult: Bool
    let accentColor: Color
    let action: () -> Void
    
    private var backgroundColor: Color {
        if showResult {
            if isCorrect {
                return .green.opacity(0.3)
            } else if isSelected {
                return .red.opacity(0.3)
            }
        } else if isSelected {
            return accentColor.opacity(0.3)
        }
        return Color.white.opacity(0.05)
    }
    
    private var borderColor: Color {
        if showResult {
            if isCorrect {
                return .green
            } else if isSelected {
                return .red
            }
        } else if isSelected {
            return accentColor
        }
        return Color.clear
    }
    
    private var iconName: String? {
        if showResult {
            if isCorrect {
                return "checkmark.circle.fill"
            } else if isSelected {
                return "xmark.circle.fill"
            }
        }
        return nil
    }
    
    var body: some View {
        Button(action: {
            if !showResult {
                action()
            }
        }) {
            HStack {
                Text(text)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.leading)
                
                Spacer()
                
                if let icon = iconName {
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(isCorrect ? .green : .red)
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(backgroundColor)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(borderColor, lineWidth: 2)
            )
        }
        .disabled(showResult)
    }
}

struct QuizView_Previews: PreviewProvider {
    static var previews: some View {
        QuizView(category: .technology)
    }
}
