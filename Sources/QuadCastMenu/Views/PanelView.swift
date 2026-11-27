import SwiftUI

struct PanelView: View {
    @ObservedObject var model: Model

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                SectionTag(runes: "ᛚᛁᚷᚺᛏ", title: "LIGHT")
                LightSection(model: model)

                SectionTag(runes: "ᚹᛟᛁᚲᛖ", title: "VOICE").padding(.top, 4)
                VoiceSection(model: model)
                RuneRule(runes: "ᛏᛒᛖᛗᛚᛜᛞᛟᚠᚢ")
                LoginRow(model: model)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            PanelFooter(model: model)
        }
        .frame(width: 320)
        .background(
            LinearGradient(colors: [Theme.moss, Theme.bark, Theme.ember], startPoint: .top, endPoint: .bottom))
        .environment(\.colorScheme, .dark)
        .onAppear {
            model.refreshMic()
            model.refreshLogin()
        }
    }
}
