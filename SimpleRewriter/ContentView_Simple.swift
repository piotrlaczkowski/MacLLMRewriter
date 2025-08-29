import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Text("Simple Rewriter")
                .font(.title)
                .padding()

            Text("Modern UI will be here")
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
