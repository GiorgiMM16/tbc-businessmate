//
//  RegisterPageViewModel.swift
//  BusinessMate
//
//  Created by Giorgi Michitashvili on 3/12/26.
//

import Foundation
internal import Combine
import FirebaseAuth

class RegisterPageViewModel: ObservableObject {
    
    @Published var errorMessage: String = ""
    @Published var registrationSuccess: Bool = false
    
    func registerUser(email: String, password: String) {
        // 1. Basic validation
        guard !email.isEmpty, !password.isEmpty else {
            self.errorMessage = "გთხოვთ შეავსოთ ყველა ველი" // "Please fill all fields"
            return
        }
        
        // 2. The Firebase Call to CREATE a user
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] authResult, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                
                // Success!
                self?.errorMessage = ""
                self?.registrationSuccess = true
                print("Successfully registered user: \(authResult?.user.uid ?? "")")
            }
        }
    }
}
