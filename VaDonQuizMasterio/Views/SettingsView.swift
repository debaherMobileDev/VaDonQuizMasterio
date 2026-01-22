//
//  SettingsView.swift
//  VaDon QuizMasterio
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = SettingsViewModel()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = true
    
    @State private var showingAvatarPicker = false
    @State private var showingDeleteConfirmation = false
    @State private var tempUsername = ""
    
    private let backgroundColor = Color(hex: "1D1F30")
    private let accentColor = Color(hex: "FE284A")
    
    var body: some View {
        NavigationView {
            ZStack {
                backgroundColor.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 25) {
                        // Profile Section
                        profileSection
                        
                        // Stats Section
                        statsSection
                        
                        // Achievements Section
                        achievementsSection
                        
                        // Preferences Section
                        preferencesSection
                        
                        // Danger Zone
                        dangerZoneSection
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Settings")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.gray)
                    }
                }
            }
            .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showingAvatarPicker) {
            AvatarPickerView(selectedAvatar: viewModel.userProfile.avatarStyle) { avatar in
                viewModel.updateAvatar(avatar)
            }
        }
        .alert("Delete Account", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                deleteAccount()
            }
        } message: {
            Text("Are you sure you want to delete your account? This will reset all your progress and cannot be undone.")
        }
        .onAppear {
            tempUsername = viewModel.userProfile.username
        }
    }
    
    private var profileSection: some View {
        VStack(spacing: 20) {
            // Avatar
            Button(action: {
                showingAvatarPicker = true
            }) {
                VStack(spacing: 12) {
                    Text(viewModel.userProfile.avatarStyle.emoji)
                        .font(.system(size: 70))
                        .frame(width: 120, height: 120)
                        .background(accentColor.opacity(0.2))
                        .cornerRadius(60)
                    
                    Text("Change Avatar")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(accentColor)
                }
            }
            
            // Username
            VStack(spacing: 10) {
                TextField("Username", text: $tempUsername, onCommit: {
                    if !tempUsername.isEmpty {
                        viewModel.updateUsername(tempUsername)
                    }
                })
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding()
                .background(Color.white.opacity(0.05))
                .cornerRadius(12)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(20)
    }
    
    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Statistics")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                StatRow(title: "Total Score", value: "\(viewModel.userProfile.score)", icon: "star.fill", accentColor: accentColor)
                StatRow(title: "Quizzes Taken", value: "\(viewModel.userProfile.totalQuizzesTaken)", icon: "list.bullet.clipboard", accentColor: accentColor)
                StatRow(title: "Correct Answers", value: "\(viewModel.userProfile.correctAnswers)", icon: "checkmark.circle.fill", accentColor: accentColor)
                StatRow(title: "Accuracy", value: String(format: "%.1f%%", viewModel.userProfile.accuracy), icon: "target", accentColor: accentColor)
                StatRow(title: "Daily Streak", value: "\(viewModel.userProfile.dailyChallengeStreak)", icon: "flame.fill", accentColor: accentColor)
            }
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(16)
        }
    }
    
    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Achievements")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            if viewModel.userProfile.achievements.isEmpty {
                Text("Complete quizzes to unlock achievements!")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(16)
            } else {
                VStack(spacing: 12) {
                    ForEach(viewModel.userProfile.achievements) { achievement in
                        AchievementRow(achievement: achievement)
                    }
                }
                .padding()
                .background(Color.white.opacity(0.05))
                .cornerRadius(16)
            }
        }
    }
    
    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Preferences")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                PreferenceToggle(title: "Sound Effects", isOn: viewModel.userProfile.preferences.soundEnabled) {
                    viewModel.toggleSound()
                }
                
                PreferenceToggle(title: "Notifications", isOn: viewModel.userProfile.preferences.notificationsEnabled) {
                    viewModel.toggleNotifications()
                }
                
                PreferenceToggle(title: "Haptic Feedback", isOn: viewModel.userProfile.preferences.hapticFeedbackEnabled) {
                    viewModel.toggleHapticFeedback()
                }
            }
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(16)
        }
    }
    
    private var dangerZoneSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Danger Zone")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.red)
            
            Button(action: {
                showingDeleteConfirmation = true
            }) {
                HStack {
                    Image(systemName: "trash.fill")
                        .foregroundColor(.red)
                    
                    Text("Delete Account")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.red)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.red)
                }
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.red.opacity(0.3), lineWidth: 1)
                )
            }
        }
    }
    
    private func deleteAccount() {
        viewModel.deleteAccount()
        hasCompletedOnboarding = false
        dismiss()
    }
}

struct StatRow: View {
    let title: String
    let value: String
    let icon: String
    let accentColor: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(accentColor)
                .frame(width: 30)
            
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(.white)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(accentColor)
        }
    }
}

struct AchievementRow: View {
    let achievement: Achievement
    
    var body: some View {
        HStack {
            Image(systemName: achievement.iconName)
                .font(.system(size: 24))
                .foregroundColor(.yellow)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(achievement.description)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
    }
}

struct PreferenceToggle: View {
    let title: String
    let isOn: Bool
    let action: () -> Void
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(.white)
            
            Spacer()
            
            Toggle("", isOn: .constant(isOn))
                .labelsHidden()
                .toggleStyle(SwitchToggleStyle(tint: Color(hex: "FE284A")))
                .onChange(of: isOn) { _ in
                    action()
                }
                .onTapGesture {
                    action()
                }
        }
    }
}

struct AvatarPickerView: View {
    @Environment(\.dismiss) var dismiss
    let selectedAvatar: AvatarStyle
    let onSelect: (AvatarStyle) -> Void
    
    @State private var tempSelection: AvatarStyle
    
    private let backgroundColor = Color(hex: "1D1F30")
    private let accentColor = Color(hex: "FE284A")
    
    init(selectedAvatar: AvatarStyle, onSelect: @escaping (AvatarStyle) -> Void) {
        self.selectedAvatar = selectedAvatar
        self.onSelect = onSelect
        _tempSelection = State(initialValue: selectedAvatar)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                backgroundColor.ignoresSafeArea()
                
                VStack {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 20) {
                        ForEach(AvatarStyle.allCases, id: \.self) { avatar in
                            Button(action: {
                                tempSelection = avatar
                            }) {
                                VStack {
                                    Text(avatar.emoji)
                                        .font(.system(size: 60))
                                        .frame(width: 100, height: 100)
                                        .background(tempSelection == avatar ? accentColor.opacity(0.3) : Color.white.opacity(0.05))
                                        .cornerRadius(20)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 20)
                                                .stroke(tempSelection == avatar ? accentColor : Color.clear, lineWidth: 3)
                                        )
                                    
                                    Text(avatar.rawValue)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Choose Avatar")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(accentColor)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        onSelect(tempSelection)
                        dismiss()
                    }) {
                        Text("Done")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(accentColor)
                    }
                }
            }
            .preferredColorScheme(.dark)
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
