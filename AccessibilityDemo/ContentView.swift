import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("SwiftUI 접근성 데모") {
                    NavigationLink("가로 스크롤 캐러셀") {
                        SwiftUICarouselView()
                    }
                }

                Section("UIKit 접근성 데모") {
                    NavigationLink("가로 스크롤 캐러셀") {
                        HorizontalCarouselView()
                    }
                }
            }
            .navigationTitle("접근성 데모")
        }
    }
}

#Preview {
    ContentView()
}
