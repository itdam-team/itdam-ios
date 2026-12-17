import SwiftUI
import SharedLogic

// SharedLogic 연결만 확인하는 최소 화면
struct ContentView: View {
    var body: some View {
        Text("잇담")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
