import SwiftUI

struct SettingView: View {
    @AppStorage("nickname") private var nickname: String = ""
    @AppStorage("catTypeRaw") private var catTypeRaw: String = CatType.type4.rawValue
    @AppStorage("starCount") private var totalStars: Int = 0


    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var showNicknameEdit = false
    @State private var editedNickname = ""

    // TODO: 실제 URL로 교체
    private let privacyURL    = URL(string: "https://app.notion.com/p/434c6ff93bc981509440f7f4e12abd1a?source=copy_link")!
    private let termsURL      = URL(string: "https://app.notion.com/p/434c6ff93bc981a99c8afcd2ee3256c3?source=copy_link")!
    private let supportURL    = URL(string: "https://app.notion.com/p/434c6ff93bc98116a260d27637177e34?source=copy_link")!

    private var catType: CatType { CatType(rawValue: catTypeRaw) ?? .type4 }

    var body: some View {
        ZStack {
            Color("P050").ignoresSafeArea()

            VStack(spacing: 0) {
                navigationBar
                    .padding(.top, 12)
                    .padding(.bottom, 20)

                ScrollView {
                    VStack(spacing: 16) {
                        profileCard
                        menuCard
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 4)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
        .alert("닉네임 편집", isPresented: $showNicknameEdit) {
            TextField("닉네임", text: $editedNickname)
            Button("저장") {
                let trimmed = editedNickname.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty { nickname = trimmed }
            }
            Button("취소", role: .cancel) {}
        }
    }

    // MARK: - Navigation Bar

    private var navigationBar: some View {
        ZStack {
            Text("설정")
                .font(.F_Navigation)
                .foregroundStyle(Color("BK"))
                .frame(maxWidth: .infinity, alignment: .center)
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image("ic_arrow_left")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 44, height: 44)
                        .foregroundStyle(Color("G500"))
                }
                Spacer()
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Profile Card

    private var profileCard: some View {
        HStack(spacing: 12) {
            Image(CatTypeRepository.content(for: catType).imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)

            VStack(alignment: .leading, spacing: 8) {
                Text(nickname.isEmpty ? "고양이" : nickname)
                    .font(.F_Title)
                    .foregroundStyle(Color("BK"))

                HStack(spacing: 4) {
                    Image("ic_star")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundStyle(Color("P400"))
                    Text("\(totalStars)개")
                        .font(.F_Title)
                        .foregroundStyle(Color("P400"))
                }
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("W"))
        )
    }

    // MARK: - Menu Card

    private var menuCard: some View {
        VStack(spacing: 0) {
            menuRow(title: "바이어트 개인정보 처리방침") { openURL(privacyURL) }
            Divider().padding(.horizontal, 16)
            menuRow(title: "바이어트 이용약관") { openURL(termsURL) }
            Divider().padding(.horizontal, 16)
            menuRow(title: "바이어트 고객 지원") { openURL(supportURL) }
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("W"))
        )
    }

    private func menuRow(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(title)
                    .font(.F_Bodymedium)
                    .foregroundStyle(Color("BK"))

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color("G400"))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 18)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Footer Links

    private var footerLinks: some View {
        VStack(alignment: .leading, spacing: 20) {
            Button {
            } label: {
                Text("약관 및 정책")
                    .font(.F_Bodymedium)
                    .foregroundStyle(Color("BK"))
            }

            Button {
            } label: {
                Text("로그아웃")
                    .font(.F_Bodymedium)
                    .foregroundStyle(Color("BK"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 4)
        .padding(.top, 4)
    }
}

#Preview {
    SettingView()
}
