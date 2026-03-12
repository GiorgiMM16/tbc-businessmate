//
//  LogInPageViewModel.swift
//  BusinessMate
//
//  Created by Giorgi Michitashvili on 3/12/26.
//


import Foundation
import FirebaseAuth
internal import Combine


class LogInPageViewModel: ObservableObject {
    
    // This will hold any error messages to show the user
    @Published var errorMessage: String = ""
    
    // The actual login function
    func loginUser(email: String, password: String) {
        // 1. Basic validation
        guard !email.isEmpty, !password.isEmpty else {
            self.errorMessage = "გთხოვთ შეავსოთ ყველა ველი"
            return
        }
        
        // 2. The Firebase Call
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] authResult, error in
            if let error = error {
                // If Firebase throws an error (wrong password, etc.), we catch it here
                self?.errorMessage = error.localizedDescription
                return
            }
            
            // Success! The user is now logged in.
            print("Successfully logged in user: \(authResult?.user.uid ?? "")")
        }
    }
}
