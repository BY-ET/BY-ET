import SwiftUI

struct PreTestView: View {
    let onStart: () -> Void
    let onBack: () -> Void

    @AppStorage("nickname") private var nickname: String = ""

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color("P050"), Color("P200")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Button(action: onBack) {
                        Image("ic_arrow_left")
                            .renderingMode(.template)
                            .foregroundColor(Color("G500"))
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)

                Image("logo_Primary_gradient 2")
                    .resizable()
                    .frame(width: 200, height: 64)
                    .padding(.top, 100)
                    .padding(.bottom, 30)

                VStack(alignment: .center, spacing: 16) {
                    Text("\(nickname)님 반갑습니다.")
                        .font(.F_Btnmedium)
                        .foregroundColor(Color("P400"))

                    Text("이제 나한테 딱 맞는 다이어트를\n시작해 볼 때입니다!")
                        .font(.F_Bodybtn)
                        .foregroundColor(Color("BK"))
                        .multilineTextAlignment(.center)

                    Text("평소 생활 습관을 몇 가지만 떠올려 보면,\n8마리 고양이 중 어떤 유형에 가까운지\n알 수 있어요.\n딱 맞지 않더라도 더 가까운 선지를\n골라 주시면 돼요.\n\n지금 바로 확인하러 가볼까요?")
                        .font(.F_Bodybtn)
                        .foregroundColor(Color("BK"))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                .padding(.horizontal, 32)
                .padding(.vertical, 32)
                .background(
                    RoundedRectangle(cornerRadius: 40)
                        .fill(Color("P100"))
                        .strokeBorder(Color.white, lineWidth: 1)
                )
                .padding(.horizontal, 20)

                Spacer()

                AppButton(title: "테스트 시작하기", style: .pink, size: .large) {
                    onStart()
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 53)
            }
        }
    }
}

#Preview {
    PreTestView(onStart: {}, onBack: {})
}
