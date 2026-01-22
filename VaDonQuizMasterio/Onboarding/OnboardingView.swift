//
//  OnboardingView.swift
//  VaDon QuizMasterio
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("username") private var username = ""
    @AppStorage("selectedAvatar") private var selectedAvatarRaw = AvatarStyle.robot.rawValue
    
    @State private var currentPage = 0
    @State private var tempUsername = ""
    @State private var tempAvatar: AvatarStyle = .robot
    
    private let backgroundColor = Color(hex: "1D1F30")
    private let accentColor = Color(hex: "FE284A")
    
    var body: some View {
        ZStack {
            backgroundColor.ignoresSafeArea()
            
            TabView(selection: $currentPage) {
                // Page 1: Welcome
                welcomePage
                    .tag(0)
                
                // Page 2: Features
                featuresPage
                    .tag(1)
                
                // Page 3: Customize
                customizePage
                    .tag(2)
                
                // Page 4: Ready
                readyPage
                    .tag(3)
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
            .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
        }
        .preferredColorScheme(.dark)
    }
    
    private var welcomePage: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // App Icon/Logo
            ZStack {
                Circle()
                    .fill(accentColor.opacity(0.2))
                    .frame(width: 150, height: 150)
                
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 70))
                    .foregroundColor(accentColor)
            }
            
            Text("VaDon QuizMasterio")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            Text("Test your knowledge with\ninteractive quizzes")
                .font(.system(size: 18, weight: .regular))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            
            Spacer()
            
            Button(action: {
                withAnimation {
                    currentPage = 1
                }
            }) {
                Text("Get Started")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(accentColor)
                    .cornerRadius(16)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
    }
    
    private var featuresPage: some View {
        VStack(spacing: 40) {
            Text("Awesome Features")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .padding(.top, 60)
            
            VStack(spacing: 30) {
                FeatureRow(icon: "brain", title: "Dynamic Quizzes", description: "Multiple categories with real-time feedback", accentColor: accentColor)
                FeatureRow(icon: "calendar.badge.clock", title: "Daily Challenges", description: "New puzzles every day to keep you engaged", accentColor: accentColor)
                FeatureRow(icon: "chart.line.uptrend.xyaxis", title: "Track Progress", description: "Monitor your scores and achievements", accentColor: accentColor)
                FeatureRow(icon: "trophy", title: "Leaderboards", description: "Compete globally and beat your best", accentColor: accentColor)
            }
            .padding(.horizontal, 30)
            
            Spacer()
            
            Button(action: {
                withAnimation {
                    currentPage = 2
                }
            }) {
                Text("Continue")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(accentColor)
                    .cornerRadius(16)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
    }
    
    private var customizePage: some View {
        VStack(spacing: 30) {
            Text("Personalize")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .padding(.top, 60)
            
            Text("Choose your avatar")
                .font(.system(size: 18))
                .foregroundColor(.gray)
            
            // Avatar Selection
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 20) {
                ForEach(AvatarStyle.allCases, id: \.self) { avatar in
                    Button(action: {
                        tempAvatar = avatar
                    }) {
                        VStack {
                            Text(avatar.emoji)
                                .font(.system(size: 50))
                                .frame(width: 80, height: 80)
                                .background(tempAvatar == avatar ? accentColor.opacity(0.3) : Color.white.opacity(0.1))
                                .cornerRadius(16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(tempAvatar == avatar ? accentColor : Color.clear, lineWidth: 3)
                                )
                            
                            Text(avatar.rawValue)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white)
                        }
                    }
                }
            }
            .padding(.horizontal, 30)
            
            // Username Input
            VStack(alignment: .leading, spacing: 10) {
                Text("Enter your username")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                
                TextField("QuizMaster", text: $tempUsername)
                    .font(.system(size: 18))
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
            }
            .padding(.horizontal, 40)
            .padding(.top, 20)
            
            Spacer()
            
            Button(action: {
                withAnimation {
                    currentPage = 3
                }
            }) {
                Text("Continue")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(accentColor)
                    .cornerRadius(16)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
    }
    
    private var readyPage: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Text(tempAvatar.emoji)
                .font(.system(size: 100))
            
            Text("You're All Set!")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Text("Let's start your quiz journey,\n\(tempUsername.isEmpty ? "QuizMaster" : tempUsername)!")
                .font(.system(size: 18))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            
            Spacer()
            
            Button(action: {
                completeOnboarding()
            }) {
                Text("Start Quizzing!")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(accentColor)
                    .cornerRadius(16)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
    }
    
    private func completeOnboarding() {
        username = tempUsername.isEmpty ? "QuizMaster" : tempUsername
        selectedAvatarRaw = tempAvatar.rawValue
        
        // Update user profile
        var profile = DataService.shared.getUserProfile()
        profile.username = username
        profile.avatarStyle = tempAvatar
        DataService.shared.saveUserProfile(profile)
        
        withAnimation {
            hasCompletedOnboarding = true
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    let accentColor: Color
    
    var body: some View {
        HStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(accentColor)
                .frame(width: 60, height: 60)
                .background(accentColor.opacity(0.2))
                .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
    }
}

// Color Extension for Hex
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView()
    }
}
