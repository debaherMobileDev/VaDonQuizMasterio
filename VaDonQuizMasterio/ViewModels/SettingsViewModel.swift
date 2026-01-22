//
//  SettingsViewModel.swift
//  VaDon QuizMasterio
//

import Foundation
import SwiftUI
import Combine

class SettingsViewModel: ObservableObject {
    @Published var userProfile: UserProfile
    @Published var showingDeleteConfirmation: Bool = false
    
    private let dataService = DataService.shared
    
    init() {
        self.userProfile = dataService.getUserProfile()
    }
    
    func updateUsername(_ newUsername: String) {
        userProfile.username = newUsername
        saveProfile()
    }
    
    func updateAvatar(_ newAvatar: AvatarStyle) {
        userProfile.avatarStyle = newAvatar
        saveProfile()
    }
    
    func toggleSound() {
        userProfile.preferences.soundEnabled.toggle()
        saveProfile()
    }
    
    func toggleNotifications() {
        userProfile.preferences.notificationsEnabled.toggle()
        saveProfile()
    }
    
    func toggleHapticFeedback() {
        userProfile.preferences.hapticFeedbackEnabled.toggle()
        saveProfile()
    }
    
    func toggleDarkMode() {
        userProfile.preferences.darkModeEnabled.toggle()
        saveProfile()
    }
    
    func deleteAccount() {
        dataService.resetUserProfile()
        userProfile = dataService.getUserProfile()
    }
    
    private func saveProfile() {
        dataService.saveUserProfile(userProfile)
    }
    
    func refreshProfile() {
        userProfile = dataService.getUserProfile()
    }
}
