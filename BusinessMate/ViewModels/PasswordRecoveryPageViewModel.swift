//
//  PasswordRecoveryPageViewModel.swift
//  BusinessMate
//
//  Created by Giorgi Michitashvili on 3/12/26.
//

import Foundation
internal import Combine
import FirebaseAuth

class PasswordRecoveryPageViewModel: ObservableObject {
    
    @Published var errorMessage: String = ""
    
    @Published var resetEmailSent: Bool = false
    
    func resetPassword(email: String) {
        guard !email.isEmpty else {
            self.errorMessage = "გთხოვთ შეიყვანოთ ელ. ფოსტა"
            return
        }
        
        self.errorMessage = ""
        
        Auth.auth().sendPasswordReset(withEmail: email) { [weak self] error in
            
           
            DispatchQueue.main.async {
                if let error = error {
                    
                    self?.errorMessage = error.localizedDescription
                    return
                }
                
                
                self?.resetEmailSent = true
                print("Reset email sent successfully to \(email)")
            }
        }
    }
}
