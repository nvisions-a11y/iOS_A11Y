import SwiftUI

// MARK: - SwiftUI 가로 스크롤 캐러셀 데모
struct SwiftUICarouselView: View {
    var body: some View {
        TabView {
            // 접근성 미적용 탭
            CarouselNotAppliedView()
                .tabItem {
                    Image(systemName: "xmark.circle")
                    Text("접근성 미적용")
                }

            // 접근성 적용 탭
            CarouselAppliedView()
                .tabItem {
                    Image(systemName: "checkmark.circle")
                    Text("접근성 적용")
                }
        }
        .navigationTitle("SwiftUI 캐러셀")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 카드 데이터 (SwiftUI용)
struct CardData: Identifiable {
    let id = UUID()
    let cardName: String
    let cardNumber: String
}

private let sampleCards: [CardData] = [
    CardData(cardName: "삼성카드", cardNumber: "**** 1234"),
    CardData(cardName: "현대카드", cardNumber: "**** 5678"),
    CardData(cardName: "신한카드", cardNumber: "**** 9012"),
    CardData(cardName: "롯데카드", cardNumber: "**** 3456"),
    CardData(cardName: "국민카드", cardNumber: "**** 7890")
]

// MARK: - 접근성 미적용 뷰
struct CarouselNotAppliedView: View {
    @State private var currentIndex: Int = 0
    @State private var showAlert = false

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // 가로 스크롤 캐러셀
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(Array(sampleCards.enumerated()), id: \.element.id) { index, card in
                        CardView(cardName: card.cardName, cardNumber: card.cardNumber)
                            .containerRelativeFrame(.horizontal, count: 1, spacing: 16)
                            .scrollTransition { content, phase in
                                content
                                    .opacity(phase.isIdentity ? 1 : 0.7)
                                    .scaleEffect(phase.isIdentity ? 1 : 0.9)
                            }
                            .id(index)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: Binding(
                get: { currentIndex },
                set: { if let newValue = $0 { currentIndex = newValue } }
            ))
            .contentMargins(.horizontal, 40, for: .scrollContent)
            .frame(height: 180)

            // 확인 버튼
            Button(action: {
                showAlert = true
            }) {
                Text("확인")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(width: 200, height: 50)
                    .background(Color.blue)
                    .cornerRadius(12)
            }

            Spacer()
        }
        .alert("선택한 결제수단", isPresented: $showAlert) {
            Button("확인", role: .cancel) {}
        } message: {
            Text("\(sampleCards[currentIndex].cardName) (\(sampleCards[currentIndex].cardNumber))")
        }
    }
}

// MARK: - 접근성 적용 뷰
struct CarouselAppliedView: View {
    @State private var currentIndex: Int = 0
    @State private var showAlert = false

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // 가로 스크롤 캐러셀 (접근성 적용)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(Array(sampleCards.enumerated()), id: \.element.id) { index, card in
                        CardView(cardName: card.cardName, cardNumber: card.cardNumber)
                            .containerRelativeFrame(.horizontal, count: 1, spacing: 16)
                            .scrollTransition { content, phase in
                                content
                                    .opacity(phase.isIdentity ? 1 : 0.7)
                                    .scaleEffect(phase.isIdentity ? 1 : 0.9)
                            }
                            .id(index)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: Binding(
                get: { currentIndex },
                set: { if let newValue = $0 { currentIndex = newValue } }
            ))
            .contentMargins(.horizontal, 40, for: .scrollContent)
            .frame(height: 180)
            // 접근성: 내부 요소 무시하고 그룹화
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("결제 카드 선택")
            .accessibilityValue("\(sampleCards[currentIndex].cardName) \(sampleCards[currentIndex].cardNumber)")
            .accessibilityAdjustableAction { direction in
                withAnimation {
                    switch direction {
                    case .increment:
                        if currentIndex < sampleCards.count - 1 {
                            currentIndex += 1
                        }
                    case .decrement:
                        if currentIndex > 0 {
                            currentIndex -= 1
                        }
                    @unknown default:
                        break
                    }
                }
            }

            // 확인 버튼
            Button(action: {
                showAlert = true
            }) {
                Text("확인")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(width: 200, height: 50)
                    .background(Color.blue)
                    .cornerRadius(12)
            }

            Spacer()
        }
        .alert("선택한 결제수단", isPresented: $showAlert) {
            Button("확인", role: .cancel) {}
        } message: {
            Text("\(sampleCards[currentIndex].cardName) (\(sampleCards[currentIndex].cardNumber))")
        }
    }
}

// MARK: - 카드 뷰 컴포넌트
struct CardView: View {
    let cardName: String
    let cardNumber: String

    var body: some View {
        VStack(alignment: .leading) {
            Text(cardName)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)

            Spacer()

            Text(cardNumber)
                .font(.body)
                .foregroundColor(.white.opacity(0.8))
        }
        .padding(20)
        .frame(height: 160)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.blue)
        .cornerRadius(12)
    }
}

#Preview {
    NavigationStack {
        SwiftUICarouselView()
    }
}
