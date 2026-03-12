//
//  PasswordRecoveryPageView.swift
//  BusinessMate
//
//  Created by Giorgi Michitashvili on 3/12/26.
//

import SwiftUI
import FirebaseAuth

struct PasswordRecoveryPageView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var emailAddress: String = ""
    @State private var password: String = ""
    @State private var viewModel = PasswordRecoveryPageViewModel()
    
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
                        .frame(height: 64)
                    
                    Text("პაროლის აღდგენა")
                        .foregroundStyle(.white)
                        .font(.custom("Inter-Bold", size: 28))
                        .bold(true)

                    Spacer()
                        .frame(height: 5)
                    
                    
                    Text("მიუთითეთ თქვენი ელ ფოსტა")
                        .foregroundStyle(.white)
                        .font(.custom("Inter-Bold", size: 14))
                    
                    Spacer()
                        .frame(height: 42)
                    
                    
                    VStack {
                    
                        Text("აღდგენის ბმული გამოიგზავნება")
                            .foregroundStyle(.gray)
                            .font(.custom("Inter-Bold", size: 14))
                        
                        Spacer()
                            .frame(height: 3)
                        
                        Text("თქვენს ელ ფოსტაზე")
                            .foregroundStyle(.gray)
                            .font(.custom("Inter-Bold", size: 14))
                        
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
                            .frame(height: 32)
                        
                        Button(action: {
                            viewModel.resetPassword(email: emailAddress)
                        }) {
                            Text("პაროლის აღდგენა")
                                .font(.custom("Inter-Bold", size: 16))
                                .foregroundColor(.white)
                                .frame(width: 312, height: 52)
                                .background(
                                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                                        .fill(Color(hex: "03C6FF"))
                                )
                        }
                        .alert("შეტყობინება გაიგზავნა", isPresented: $viewModel.resetEmailSent) {
                            Button("კარგი") {
                                dismiss()
                            }
                        } message: {
                            Text("გთხოვთ შეამოწმოთ თქვენი ელ. ფოსტა პაროლის აღსადგენად.")
                        }
                        
                        Spacer()
                            .frame(height: 25)
                        
                        
                        
                        VStack{
                            Text("ან")
                                .font(.custom("Inter-Bold", size: 10))
                                .foregroundColor(.gray)
                            
                            Spacer()
                                .frame(height: 8)
                            
                            Text("გაიხსენეთ პაროლი?")
                                .font(.custom("Inter-Bold", size: 14))
                                .foregroundColor(.gray)
                            
                            NavigationLink(destination: LoginPageView()) {
                                Text("შესვლა")
                                    .font(.custom("Inter-Bold", size: 15))
                                    .foregroundColor(Color(hex: "03C6FF"))
                                
                            }
                        }
                        
                        
                        
                        
                    }
                    .frame(width: 352, height: 380)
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
    PasswordRecoveryPageView()
}

