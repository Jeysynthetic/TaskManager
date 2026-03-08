import SwiftUI

struct ContentView: View {
    
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        switch authViewModel.authState {
        case .unauthenticated:
            LoginView()
            
        case .authenticated:
            // Placeholder — reemplazaremos cuando hagamos HomeView
            Text("Home — Coming soon")
                .font(.largeTitle)
            
        case .loading:
            // Placeholder — reemplazaremos con SplashView real
            ZStack {
                Color.black.ignoresSafeArea()
                Text("TASKS")
                    .font(.system(size: 36, weight: .black))
                    .foregroundColor(.white)
            }
        }
    }
}

#Preview {
    ContentView()
}
