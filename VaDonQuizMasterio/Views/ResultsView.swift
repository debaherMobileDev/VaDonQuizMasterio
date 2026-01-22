//
//  ResultsView.swift
//  VaDon QuizMasterio
//

import SwiftUI

struct ResultsView: View {
    let score: Int
    let correctAnswers: Int
    let totalQuestions: Int
    let category: QuizCategory?
    let isDailyChallenge: Bool
    let onDismiss: () -> Void
    
    @State private var showConfetti = false
    @StateObject private var settingsVM = SettingsViewModel()
    
    private let backgroundColor = Color(hex: "1D1F30")
    private let accentColor = Color(hex: "FE284A")
    
    private var percentage: Double {
        Double(correctAnswers) / Double(totalQuestions) * 100
    }
    
    private var performanceMessage: String {
        switch percentage {
        case 90...100: return "Outstanding! 🎉"
        case 70..<90: return "Great Job! 👏"
        case 50..<70: return "Good Effort! 💪"
        default: return "Keep Practicing! 📚"
        }
    }
    
    var body: some View {
        ZStack {
            backgroundColor.ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                // Trophy/Medal
                ZStack {
                    Circle()
                        .fill(accentColor.opacity(0.2))
                        .frame(width: 150, height: 150)
                    
                    Image(systemName: percentage >= 70 ? "trophy.fill" : "star.fill")
                        .font(.system(size: 70))
                        .foregroundColor(accentColor)
                }
                .scaleEffect(showConfetti ? 1 : 0.5)
                .opacity(showConfetti ? 1 : 0)
                .animation(.spring(response: 0.6, dampingFraction: 0.7), value: showConfetti)
                
                // Performance Message
                Text(performanceMessage)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                // Score Card
                VStack(spacing: 20) {
                    HStack {
                        VStack(spacing: 8) {
                            Text("\(correctAnswers)/\(totalQuestions)")
                                .font(.system(size: 40, weight: .bold))
                                .foregroundColor(accentColor)
                            
                            Text("Correct")
                                .font(.system(size: 16))
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity)
                        
                        Divider()
                            .frame(height: 60)
                            .background(Color.white.opacity(0.2))
                        
                        VStack(spacing: 8) {
                            Text("\(score)")
                                .font(.system(size: 40, weight: .bold))
                                .foregroundColor(accentColor)
                            
                            Text("Points")
                                .font(.system(size: 16))
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    
                    // Accuracy
                    VStack(spacing: 10) {
                        Text("Accuracy")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                        
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.white.opacity(0.1))
                                .frame(height: 20)
                            
                            RoundedRectangle(cornerRadius: 10)
                                .fill(accentColor)
                                .frame(width: UIScreen.main.bounds.width * 0.7 * (percentage / 100), height: 20)
                        }
                        .frame(maxWidth: .infinity)
                        
                        Text(String(format: "%.0f%%", percentage))
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .padding(30)
                .background(Color.white.opacity(0.05))
                .cornerRadius(25)
                .padding(.horizontal)
                
                // New Achievements
                if !settingsVM.userProfile.achievements.isEmpty,
                   let latestAchievement = settingsVM.userProfile.achievements.last {
                    HStack {
                        Image(systemName: latestAchievement.iconName)
                            .font(.system(size: 24))
                            .foregroundColor(.yellow)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Achievement Unlocked!")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Text(latestAchievement.title)
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                    }
                    .padding()
                    .background(Color.yellow.opacity(0.1))
                    .cornerRadius(16)
                    .padding(.horizontal)
                }
                
                Spacer()
                
                // Action Buttons
                VStack(spacing: 15) {
                    Button(action: onDismiss) {
                        Text("Back to Home")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(accentColor)
                            .cornerRadius(16)
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 30)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.2)) {
                showConfetti = true
            }
            settingsVM.refreshProfile()
        }
    }
}

struct ResultsView_Previews: PreviewProvider {
    static var previews: some View {
        ResultsView(score: 250, correctAnswers: 8, totalQuestions: 10, category: .technology, isDailyChallenge: false) {}
    }
}
