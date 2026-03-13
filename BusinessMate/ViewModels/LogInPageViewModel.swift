//
//  LogInPageViewModel.swift
//  BusinessMate
//
//  Created by Giorgi Michitashvili on 3/12/26.
//


import Foundation
import FirebaseAuth
internal import Combine


@MainActor
final class LogInPageViewModel: ObservableObject {
    @Published var errorMessage: String = ""
    @Published var isLoggedIn: Bool = false   // ✅ add
    
    func loginUser(email: String, password: String) {
        errorMessage = ""
        
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    self?.isLoggedIn = false
                } else {
                    self?.isLoggedIn = true   // ✅ triggers navigation
                }
            }
        }
    }
}
