//
//  RegisterPageView.swift
//  BusinessMate
//
//  Created by Giorgi Michitashvili on 3/12/26.
//

//
//  SwiftUIView.swift
//  BusinessMate
//
//  Created by Giorgi Michitashvili on 3/12/26.
//

import SwiftUI
import FirebaseAuth

struct RegisterPageView: View {
    
    @State private var emailAddress: String = ""
    @State private var password: String = ""
    @State private var repeatPassword: String = ""
    @State private var name: String = ""
    @StateObject private var viewModel = RegisterPageViewModel()
    @State private var isAcceptedToTermsAndConditions: Bool = false
    
    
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
                    
                    Spacer()
                        .frame(height: 73)
                    
                    Image("tbs_logo_main")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 75, height: 75)
                        .padding(.top, -30)
                    
                    Spacer()
                        .frame(height: 50)
                    
                    
                    VStack {
                        Text("რეგისტრაცია")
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
                            .frame(height: 12)
                        
                        HStack {
                            Text("სახელი")
                                .foregroundStyle(Color(hex: "424242"))
                                .font(.custom("Inter-Bold", size: 13))
                            Spacer()
                                .frame(width: 251)
                            
                        }
                        HStack {
                            HStack(spacing: 12) {
                                Image(systemName: "person")
                                    .foregroundStyle(.gray)
                                
                                TextField("სახელი", text: $name)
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
                            .frame(height: 12)
                        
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
                                
                                SecureField("*********", text: $password)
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
                            .frame(height: 12)
                        
                        HStack {
                            Text("გაიმეორე პაროლი")
                                .foregroundStyle(Color(hex: "424242"))
                                .font(.custom("Inter-Bold", size: 13))
                            Spacer()
                                .frame(width: 185)
                            
                        }
                        
                        
                        
                        HStack {
                            HStack(spacing: 12) {
                                Image(systemName: "lock.fill")
                                    .foregroundStyle(.gray)
                                
                                SecureField("*********", text: $repeatPassword)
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
                        
                        
                        Button(action: {
                            isAcceptedToTermsAndConditions.toggle()
                        }) {
                            HStack(spacing: 10) {
                                // The magic happens here: it checks the state and picks the right icon
                                Image(systemName: isAcceptedToTermsAndConditions ? "checkmark.square.fill" : "square")
                                // Uses your brand blue when checked, grey when empty
                                    .foregroundColor(isAcceptedToTermsAndConditions ? Color(hex: "0099CC") : .gray)
                                    .font(.system(size: 20))
                                
                                Text("ვეთანხმები წესებსა და პირობებს")
                                    .font(.custom("Inter-bold", size: 13))
                                    .foregroundColor(Color(hex: "03C6FF"))
                                Spacer()
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal, 24)
                        
                        Spacer()
                            .frame(height: 23)
                        
                        
                        
                        Button(action: {
                            // This tells your ViewModel to talk to Firebase
                            viewModel.registerUser(email: emailAddress, password: password)
                        }) {
                            Text("რეგისტრაცია") // "Register" in Georgian
                                .font(.custom("Inter-Bold", size: 16))
                                .foregroundColor(.white)
                                .frame(width: 312, height: 52)
                                .background(
                                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                                        .fill(Color(hex: "03C6FF")) // Your brand color
                                )
                        }
                        
                        
                    }
                    .frame(width: 352, height: 605)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(.white)
                        
                        
                    )
                    
                    Spacer()
                        .frame(height: 10)
                    
                    Text("უკვე გაქვთ ანგარიში")
                        .foregroundStyle(.white)
                        .font(.custom("Inter-Bold", size: 14))
                    
                    
                    Spacer()
                        .frame(height: 1)
                    
                    NavigationLink(destination: LoginPageView()) {
                        Text("შესვლა")
                            .font(.custom("Inter-Bold", size: 15))
                            .foregroundColor(.white)
                            .frame(width: 312, height: 52)
                            .bold()
                    }
                }
            }
            .navigationDestination(isPresented: $viewModel.registrationSuccess) {
                HomePageView()
                    .navigationBarBackButtonHidden(true)
            }
        }
        
    }
}

#Preview {
    RegisterPageView()
}
