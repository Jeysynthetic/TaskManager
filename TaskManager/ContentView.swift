import SwiftUI

struct ContentView: View {
    
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        switch authViewModel.authState {
            
        case .unauthenticated:
            LoginView()
            
        case .authenticated:
            // MainTabView contiene Home + Calendar + Timer + Profile
            MainTabView()
            
        case .loading:
            SplashView()
        }
    }
}

// MARK: - Splash View

struct SplashView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 8) {
                Text("TASKS")
                    .font(.system(size: 52, weight: .black))
                    .foregroundColor(.white)
                    .tracking(2)
                
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(0.8)
                    .padding(.top, 8)
            }
        }
    }
}
#Preview {
    ContentView()
}
