//
//  HomeView.swift
//  VaDon QuizMasterio
//

import SwiftUI

struct HomeView: View {
    @StateObject private var settingsVM = SettingsViewModel()
    @State private var selectedCategory: QuizCategory? = nil
    @State private var showingSettings = false
    @State private var showingDailyChallenge = false
    
    private let backgroundColor = Color(hex: "1D1F30")
    private let accentColor = Color(hex: "FE284A")
    
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                backgroundColor.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 25) {
                        // Header
                        headerSection
                        
                        // Stats Card
                        statsCard
                        
                        // Daily Challenge
                        dailyChallengeCard
                        
                        // Categories
                        categoriesSection
                    }
                    .padding()
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .sheet(item: $selectedCategory) { category in
                QuizView(category: category)
            }
            .sheet(isPresented: $showingDailyChallenge) {
                DailyChallengeView()
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .preferredColorScheme(.dark)
        .onAppear {
            settingsVM.refreshProfile()
        }
    }
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("Hello, \(settingsVM.userProfile.username)!")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("Ready for a challenge?")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Button(action: {
                showingSettings = true
            }) {
                Text(settingsVM.userProfile.avatarStyle.emoji)
                    .font(.system(size: 35))
                    .frame(width: 60, height: 60)
                    .background(accentColor.opacity(0.2))
                    .cornerRadius(30)
            }
        }
    }
    
    private var statsCard: some View {
        VStack(spacing: 15) {
            HStack(spacing: 20) {
                StatItem(title: "Score", value: "\(settingsVM.userProfile.score)", icon: "star.fill", accentColor: accentColor)
                StatItem(title: "Quizzes", value: "\(settingsVM.userProfile.totalQuizzesTaken)", icon: "list.bullet.clipboard", accentColor: accentColor)
                StatItem(title: "Accuracy", value: String(format: "%.0f%%", settingsVM.userProfile.accuracy), icon: "target", accentColor: accentColor)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(20)
    }
    
    private var dailyChallengeCard: some View {
        Button(action: {
            showingDailyChallenge = true
        }) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "calendar.badge.clock")
                            .font(.system(size: 24))
                            .foregroundColor(accentColor)
                        
                        Text("Daily Challenge")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    Text("Complete today's challenge")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    if settingsVM.userProfile.dailyChallengeStreak > 0 {
                        HStack(spacing: 5) {
                            Image(systemName: "flame.fill")
                                .foregroundColor(.orange)
                            Text("\(settingsVM.userProfile.dailyChallengeStreak) day streak!")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.orange)
                        }
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(accentColor)
            }
            .padding()
            .background(
                LinearGradient(gradient: Gradient(colors: [accentColor.opacity(0.3), accentColor.opacity(0.1)]), 
                              startPoint: .topLeading, 
                              endPoint: .bottomTrailing)
            )
            .cornerRadius(20)
        }
    }
    
    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Categories")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            LazyVGrid(columns: columns, spacing: 15) {
                ForEach(QuizCategory.allCases, id: \.self) { category in
                    CategoryCard(category: category, accentColor: accentColor) {
                        selectedCategory = category
                    }
                }
            }
        }
    }
}

struct StatItem: View {
    let title: String
    let value: String
    let icon: String
    let accentColor: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(accentColor)
            
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
            
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
    }
}

struct CategoryCard: View {
    let category: QuizCategory
    let accentColor: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: category.iconName)
                    .font(.system(size: 40))
                    .foregroundColor(accentColor)
                    .frame(height: 60)
                
                Text(category.rawValue)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 140)
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(accentColor.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

struct DailyChallengeView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        QuizView(category: nil, isDailyChallenge: true)
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
    }
}
