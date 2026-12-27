//
//  ParentDashboardViewModel.swift
//  FYP
//
//  Created by Adeel Ahmed  on 27/12/2026.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class ParentDashboardViewModel: ObservableObject {
    @Published var profile: [ParentModel]  = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func loadProfile() async {
//        guard let Pid = UserDefaults.standard.integer(forKey: "user_id") else {
//            errorMessage = "No Children found. Please log in again."
//            return
//        }
        guard let parentId = UserDefaults.standard.object(forKey: "user_id") as? Int else {
            errorMessage = "Please log in again."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            profile = try await ParentService.shared.fetchProfile(parentId: parentId)
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}
