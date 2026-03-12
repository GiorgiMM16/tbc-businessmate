//
//  SwiftUIView.swift
//  BusinessMate
//
//  Created by Giorgi Michitashvili on 3/12/26.
//

import SwiftUI

struct LoginPageView: View {
    
    @State private var emailAddress: String = ""
    @State private var password: String = ""
    @StateObject private var viewModel = LogInPageViewModel()
    
    var body: some View {
        
        NavigationStack {
            ZStack{
                LinearGradient(
                    colors: [
                        Color(hex: "03C6FF"),
                        Color(hex: "0099CC")
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack {
                    Image("tbs_logo_main")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 75, height: 75)
                        .padding(.top, -30)
                    
                    Spacer()
                        .frame(height: 112)
                    
                    
                    VStack {
                        Text("ავტორიზაცია")
                            .foregroundStyle(Color(hex: "03C6FF"))
                            .font(.custom("Inter-Bold", size: 28))
                        
                        Spacer()
                            .frame(height: 29)
                        
                        HStack {
                            Text("ელ ფოსტა")
                                .foregroundStyle(Color(hex: "424242"))
                                .font(.custom("Inter-Bold", size: 13))
                            Spacer()
                                .frame(width: 240)
                            
                        }
                        HStack {
                            HStack(spacing: 12) {
                                Image(systemName: "envelope.fill")
                                    .foregroundStyle(.gray)
                                
                                
                                TextField("ელ.ფოსტა", text: $emailAddress)
                                    .font(.custom("Inter-Regular", size: 15))
                                    .keyboardType(.emailAddress)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                            }
                            .foregroundStyle(Color(hex: "757575"))
                            .padding(.horizontal, 16)
                            .frame(width: 312, height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 15, style: .continuous)
                                    .fill(Color(hex: "E0E0E0"))
                            )
                            
                        }
                        
                        Spacer()
                            .frame(height: 25)
                        
                        HStack {
                            Text("პაროლი")
                                .foregroundStyle(Color(hex: "424242"))
                                .font(.custom("Inter-Bold", size: 13))
                            Spacer()
                                .frame(width: 251)
                            
                        }
                        HStack {
                            HStack(spacing: 12) {
                                Image(systemName: "lock.fill")
                                    .foregroundStyle(.gray)
                                
                                SecureField("პაროლი", text: $password)
                                    .font(.custom("Inter-Regular", size: 15))
                                    .textContentType(.password)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .submitLabel(.go)
                            }
                            .foregroundStyle(Color(hex: "757575"))
                            .padding(.horizontal, 16)
                            .frame(width: 312, height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 15, style: .continuous)
                                    .fill(Color(hex: "E0E0E0"))
                            )
                            
                            
                        }
                        
                        Spacer()
                            .frame(height: 20)
                        
                        HStack{
                            NavigationLink(destination: RegisterPageView()) {
                                Text("რეგისტრაცია") // "Register" in Georgian
                                    .font(.custom("Inter-Bold", size: 13))
                                    .foregroundColor(Color(hex: "03C6FF"))
                                
                            }
                            
                            Spacer()
                                .frame(width: 92)
                            
                            NavigationLink(destination: PasswordRecoveryPageView()) {
                                Text("პაროლის აღდგენა")
                                    .font(.custom("Inter-Bold", size: 13))
                                    .foregroundColor(Color(hex: "03C6FF"))
                                
                            }
                        }
                        
                        Spacer()
                            .frame(height: 92)
                        
                        Button(action: {
                            viewModel.loginUser(email: emailAddress, password: password)
                        }) {
                            Text("შესვლა")
                                .font(.custom("Inter-Bold", size: 16))
                                .foregroundColor(.white)
                                .frame(width: 312, height: 52)
                                .background(
                                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [Color(hex: "03C6FF"), Color(hex: "0099CC")],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                )
                        }
                        
                        if !viewModel.errorMessage.isEmpty {
                            Text(viewModel.errorMessage)
                                .foregroundColor(.red)
                                .font(.caption)
                                .padding(.top, 8)
                        }
                        
                        
                    }
                    .frame(width: 352, height: 480)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(.white)
                        
                    )
                }
                
                
                
            }
        }
        
        
    }
    
}

#Preview {
    LoginPageView()
}
