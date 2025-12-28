import SwiftUI


struct SignInWithEmailScreen: View {

    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isSecure: Bool = true
    @StateObject private var viewModel = EmailAuthViewModel()

    // NEW — Navigation Path
    @Binding var path: NavigationPath

    @State private var showAlert = false
    @State private var alertMessage = ""

    var body: some View {
//        NavigationStack(path: $path) {   // ⬅️ Modern Navigation
            ZStack {
                // 💙 Background Gradient
                LinearGradient(
                    colors: [
                        Color(red: 0.93, green: 0.96, blue: 1.0),
                        Color(red: 0.78, green: 0.86, blue: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 24) {
                    Spacer()

                    // Title
                    VStack(spacing: 8) {
                        Text("Sign in with Email")
                            .font(.title)
                            .fontWeight(.bold)

                        Text("Welcome back! Please enter your details.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }

                    // Email
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Email")
                            .font(.caption)
                            .foregroundColor(.gray)

                        TextField("Enter your email", text: $email)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                    }.padding(.horizontal, 32)

                    // Password
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Password")
                            .font(.caption)
                            .foregroundColor(.gray)

                        HStack {
                            if isSecure {
                                SecureField("Enter your password", text: $password)
                            } else {
                                TextField("Enter your password", text: $password)
                            }

                            Button {
                                withAnimation { isSecure.toggle() }
                            } label: {
                                Image(systemName: isSecure ? "eye.slash.fill" : "eye.fill")
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(10)
                        .background(Color.white)
                        .cornerRadius(10)
                        .shadow(color: Color.gray.opacity(0.1), radius: 3, x: 0, y: 2)
                    }
                    .padding(.horizontal, 32)

                    // Sign In Button
                    Button {
                        Task { await performSignIn() }
                    } label: {
                        Text("Sign In")
                            .font(.system(size: 16, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                            .padding(.horizontal, 32)
                    }

                    // Sign Up Link
                    HStack {
                        Text("Don’t have an account?")
                            .foregroundColor(.gray)

                        Button("Sign Up") {
                            path.append(AppRoute.signup)
                        }.foregroundColor(.blue)
                    }

                    Spacer()

                    Text("Built with AI • Powered by CoreML & Firebase")
                        .font(.footnote)
                        .foregroundColor(.gray)
                        .padding(.bottom)
                }
//            }
            .alert(alertMessage, isPresented: $showAlert) {
                Button("OK", role: .cancel) {}
            }
        }
    }

    // MARK: - Sign In Logic
    func performSignIn() async {

        guard !email.isEmpty else { return showAlert("Enter your email") }
        guard isValidEmail(email) else { return showAlert("Enter a valid email") }
        guard !password.isEmpty else { return showAlert("Enter password") }

        let success = await viewModel.signIn(email: email, password: password)

        if success {
            path.append(AppRoute.dashboard)
        } else {
            showAlert(viewModel.errorMessage ?? "Login failed")
        }
    }

    func showAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }

    func isValidEmail(_ email: String) -> Bool {
        let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        return NSPredicate(format: "SELF MATCHES %@", pattern)
            .evaluate(with: email)
    }
}

#Preview {
    SignInWithEmailScreen(path: .constant(NavigationPath()))
}
