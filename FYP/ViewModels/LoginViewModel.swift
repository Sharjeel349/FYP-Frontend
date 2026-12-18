import Foundation
import SwiftUI
import Combine

@MainActor
class LoginViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var navigateToHome = false
    @Published var loggedInRole: String = "Student"
    
    func logout() {
        NotificationManager.shared.reset()
        AuthService.shared.logout()
        email = ""
        password = ""
        errorMessage = nil
        navigateToHome = false
    }

    func performLogin() async {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter both email and password."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await AuthService.shared.login(email: email, password: password)
            print("Successfully logged in as: \(response.name) with role \(response.role)")
            self.loggedInRole = response.role
            
            if response.role.lowercased() == "student" {
                NotificationManager.shared.resetAndStartMonitoring()
            }
            
            self.navigateToHome = true
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}
