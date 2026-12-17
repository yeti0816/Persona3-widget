import SwiftUI

@main
struct MOONApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 12) {
                Text("MOON").font(.system(size: 34, weight: .black))
                Text("홈 화면에 MOON 위젯을 추가해 주세요.")
                Text("위젯 갤러리에서 MOON을 선택하고 중간 크기로 추가하세요.")
                    .font(.footnote).multilineTextAlignment(.center)
            }
            .padding(28).frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(red: 0.03, green: 0.12, blue: 0.42))
            .foregroundStyle(.white)
        }
    }
}
