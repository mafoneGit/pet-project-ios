//
//  ContentView.swift
//  pet-project-ios
//
//  Created by Evgenii Lialin on 19/01/2026.
//

import SwiftUI

struct ContentView: View {
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isSecure: Bool = true
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var isLoggedIn: Bool = false
    @State private var username: String = ""

    var body: some View {
        Group {
            if isLoggedIn {
                WelcomeView(username: username, onLogout: { isLoggedIn = false })
            } else {
                loginView
            }
        }
        .animation(.default, value: isLoggedIn)
        .padding()
    }

    private var loginView: some View {
        VStack(spacing: 16) {
            VStack(spacing: 8) {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 72, height: 72)
                    .foregroundStyle(.tint)
                Text("Добро пожаловать")
                    .font(.title).bold()
                Text("Войдите в аккаунт, чтобы продолжить")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.bottom, 8)

            VStack(spacing: 12) {
                LoginTextField(text: $email)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.secondary.opacity(0.08))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.secondary.opacity(0.2))
                    )

                Group {
                    if isSecure {
                        SecureField("Пароль", text: $password)
                    } else {
                        TextField("Пароль", text: $password)
                    }
                }
                .autocorrectionDisabled()
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.secondary.opacity(0.08))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.secondary.opacity(0.2))
                )
                .overlay(alignment: .trailing) {
                    Button(action: { isSecure.toggle() }) {
                        Image(systemName: isSecure ? "eye.slash" : "eye")
                            .foregroundStyle(.secondary)
                            .padding(.trailing, 12)
                    }
                }
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }

            Button(action: signIn) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(.circular)
                    }
                    Text("Войти")
                        .bold()
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!isFormValid || isLoading)

            Button("Забыли пароль?") {
                // TODO: восстановление пароля
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
            .padding(.top, 4)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: 420)
    }

    private var isFormValid: Bool {
        !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !password.isEmpty
    }

    private func signIn() {
        errorMessage = nil
        guard isFormValid else {
            errorMessage = "Проверьте e-mail и пароль"
            return
        }
        isLoading = true
        let login = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let pass = password
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            isLoading = false
            if login == "admin" && pass == "admin" {
                username = login
                isLoggedIn = true
            } else {
                errorMessage = "Неверные учётные данные"
            }
        }
    }
}

private struct WelcomeView: View {
    var username: String
    var onLogout: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "hand.wave.fill")
                .font(.system(size: 64))
                .foregroundStyle(.tint)
            Text("Добрый день, \(username)")
                .font(.largeTitle).bold()
            Text("Рады вас видеть!")
                .foregroundStyle(.secondary)
            Button("Выйти") { onLogout() }
                .buttonStyle(.bordered)
                .padding(.top, 8)
            Spacer()
        }
        .frame(maxWidth: 480)
        .padding()
    }
}

private struct LoginTextField: View {
    @Binding var text: String

    var body: some View {
        #if os(iOS)
        if #available(iOS 15.0, *) {
            TextField("E-mail", text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        } else {
            TextField("E-mail", text: $text)
                .autocapitalization(.none)
                .autocorrectionDisabled()
        }
        #else
        TextField("E-mail", text: $text)
            .autocorrectionDisabled()
        #endif
    }
}

#Preview {
    ContentView()
}
