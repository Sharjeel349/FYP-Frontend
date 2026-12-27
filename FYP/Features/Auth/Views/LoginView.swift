//
//  LoginView.swift
//  FYP
//
//  Created by Sharjeel Ahmed on 11/02/2026.
//

import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel = LoginViewModel()
    @State private var showServerConfig: Bool = false
    
    var body: some View {
        // 2. Setup navigation to your home screen
        NavigationStack {
            ZStack {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        hideKeyboard()
                    }

                ScrollView(showsIndicators: false) {
                    VStack {
                        topCard
                        formCard
                        Spacer(minLength: 20)
                    }
                    .padding(.horizontal)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                hideKeyboard()
            }
            // Navigate to Home when login is successful
            .navigationDestination(isPresented: $viewModel.navigateToHome) {
                if viewModel.loggedInRole.lowercased() == "teacher" {
                    AdvisorDashboardView(onLogout: viewModel.logout)
                        .navigationBarBackButtonHidden()
                } else if viewModel.loggedInRole.lowercased() == "admin" {
                    QuestionTrendsView(scope: .overall)
                        .navigationBarBackButtonHidden()
                        .toolbar {
                            ToolbarItem(placement: .topBarLeading) {
                                Button("Logout", action: viewModel.logout)
                                    .foregroundStyle(.red)
                            }
                        }
                } else if viewModel.loggedInRole.lowercased() == "psychiatrist" {
                    PsychiatristDashboardView()
                        .navigationBarBackButtonHidden()
                } else if viewModel.loggedInRole.lowercased() == "parent" {
                    ParentView(onLogout: viewModel.logout)
                        .navigationBarBackButtonHidden()
                } else {
                    ChatSessionsScreen(onLogout: viewModel.logout)
                        .navigationBarBackButtonHidden()
                }
            }
            .sheet(isPresented: $showServerConfig) {
                ServerConfigSheet()
                    .presentationDetents([.medium, .height(380)])
                    .presentationDragIndicator(.visible)
            }
        }
    }
    var topCard:some View {
        ZStack{
            Image("Selection")
                .background(
                    .main
                ).cornerRadius(12)
                .shadow(color: Color.black.opacity(0.5),radius: 6,x: 0,y: 5)
                Image(systemName: "book")
                    .font(.largeTitle)
                    .foregroundStyle(.white)
                    .padding()
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.gradientStart,Color.gradientend]), startPoint: .bottom, endPoint: .top)
                    ).cornerRadius(12)
            VStack {
                HStack {
                    Spacer()
                    Button(action: {
                        showServerConfig = true
                    }) {
                        Image(systemName: "gearshape.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding(10)
                            .background(Color.black.opacity(0.25))
                            .clipShape(Circle())
                    }
                    .padding(.top, 44)
                    .padding(.trailing, 16)
                }
                Spacer()
                Text("University AI Advisor")
                    .font(.title)
                    .bold()
                    .padding(.bottom,20)
            }

        }
        .ignoresSafeArea()
        .frame(height: 220)
    }
    
    
    var formCard: some View {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome Back")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("Sign in with your BIIT account")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Text("Email Address").padding(.top, 24)
                CustomTextField(text: $viewModel.email, placeholder: "email@BIIT.EDU", icon: "envelope.fill")
                    .padding(.top, 8)
                    // Handy modifiers for emails:
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                
                Text("Password").padding(.top, 20)
                CustomTextField(text: $viewModel.password, placeholder: "Password", icon: "lock.fill", isPasswordField: true)
                    .padding(.top, 8)
                
                // Show errors if they exist
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                        .padding(.top, 10)
                }
                
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .padding(.top, 40)
                } else {
                    CustomButton(placeholder: "Sign In", action: {
                        Task {
                            await viewModel.performLogin()
                        }
                    })
                    .padding(.top, 40)
                }
            }
            .padding()
            .padding(.vertical, 30)
            .background(Color.main)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.5), radius: 6, x: 0, y: 5)
        }
    }

extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

