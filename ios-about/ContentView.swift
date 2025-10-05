//
//  ContentView.swift
//  ios-about
//
//  Created by 劉耀升 on 2025/10/3.
//

import SwiftUI
import AVFoundation

struct ContentView: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase

    // 背景音樂播放器：BGM.mp3、音量 0.3、無限循環
    @State private var bgm = BGMPlayer(
        filename: "BGM",
        fileExtension: "mp3",
        volume: 0.3,
        loop: true
    )
    @State private var isMuted: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                heroSection
                synopsisSection
                infoSection
                castSection
                linksSection
                footerSection
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background(
            ZStack {
                // 以背景圖片取代原本的紫色漸層
                Image("backgroundposter")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                // 讓內容更可讀的淡淡遮罩（可依需要調整透明度）
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.55),
                        Color.black.opacity(0.25)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            }
            .allowsHitTesting(false) // 確保不影響捲動/點擊
        )
        // 浮動靜音鍵（固定右上角）
        .overlay(alignment: .topTrailing) {
            Button {
                isMuted.toggle()
                bgm.setMuted(isMuted)
            } label: {
                Label(isMuted ? "取消靜音" : "靜音", systemImage: isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                    .labelStyle(.iconOnly)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(10)
                    .background(.ultraThinMaterial, in: Circle())
                    .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 4)
            }
            .padding(.top, 12)
            .padding(.trailing, 14)
            .accessibilityLabel(isMuted ? "取消靜音" : "靜音")
            .accessibilityAddTraits(.isButton)
        }
        // 畫面出現就播放並套用靜音狀態，離開就停止
        .onAppear {
            bgm.play()
            bgm.setMuted(isMuted)
        }
        .onDisappear { bgm.stop() }
        // iOS 17 新版 API：兩參數 (oldPhase, newPhase)
        .onChange(of: scenePhase, initial: false) { oldPhase, newPhase in
            switch newPhase {
            case .active:
                bgm.play()
                bgm.setMuted(isMuted)
            case .inactive, .background:
                bgm.pause()
            @unknown default:
                break
            }
        }
    }

    // MARK: - heroSection 主頁橫幅：標題/副標 + 兩個主要行動按鈕 + 海報（還原到圓角未修版）
    private var heroSection: some View {
        VStack(spacing: 14) {
                // 海報圖放在大標題上方
            Image("海報2")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 300)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: .black.opacity(0.3), radius: 12, x: 0, y: 8)
                .accessibilityHidden(true)

            Text("劇場版『鏈鋸人 蕾潔篇』")
                .font(.system(.largeTitle, design: .rounded))
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .shadow(radius: 8)

            Text("一切從雨天的邂逅開始。青春、炸藥與契約交織的危險戀曲。")
                .font(.system(.headline, design: .rounded))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.9))
                .padding(.horizontal)

            HStack(spacing: 12) {
                Link(destination: URL(string: "https://www.youtube.com/watch?v=c--np1lcdgQ")!) {
                    Label("預告片", systemImage: "play.circle.fill")
                            .font(.headline)
                            .padding(.vertical, 10)
                            .padding(.horizontal, 16)
                            .background(.ultraThinMaterial.opacity(0.6), in: Capsule())
                }

                Link(destination: URL(string: "https://chainsawman.dog/movie_reze/")!) {
                    Label("官方網站", systemImage: "globe")
                        .font(.headline)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 16)
                        .background(.ultraThinMaterial.opacity(0.6), in: Capsule())
                }
            }
            .foregroundStyle(.white)
            .padding(.top, 4)
        }
        .padding(24)
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.25), radius: 12, x: 0, y: 8)
    }

    // MARK: - 簡介 + 預覽跑馬燈
    private var synopsisSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "簡介", icon: "text.justify.left")

            Text("""
            淀治在雨天遇見了神祕少女「蕾潔」。甜蜜與危險的距離只差一個微笑——當炸彈的引線被點燃，愛與謊言將把一切推向失控的臨界點。
            """)
            .font(.body)
            .foregroundStyle(.white.opacity(0.95))
            .lineSpacing(6)

            // 手動切換的預覽跑馬燈
            PreviewCarousel(images: ["preview1", "preview2", "preview3", "preview4", "preview5"])
                .padding(.top, 4)
        }
        .padding(16)
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.25), radius: 12, x: 0, y: 8)
    }

    // MARK: - 基本資訊卡片（2 欄）
    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "基本資訊", icon: "info.circle")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                InfoItem(icon: "calendar", title: "上映日期", value: "2025-09-24")
                InfoItem(icon: "clock", title: "片長", value: "100 分鐘")
                InfoItem(icon: "checkmark.seal", title: "分級", value: "輔15級")
                InfoItem(icon: "megaphone", title: "導演", value: "吉原達矢")
                InfoItem(icon: "book.closed", title: "原作", value: "藤本樹")
                InfoItem(icon: "building.2", title: "製作", value: "MAPPA")
            }
        }
        .padding(16)
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.25), radius: 12, x: 0, y: 8)
    }

    // MARK: - 主要角色（大張角色海報輪播）
    private var castSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "主要角色", icon: "person.2.fill")

            CharacterCarousel(
                characters: [
                    Character(name: "淀治 Denji", role: "鏈鋸人", actor: "CV.戶谷菊之介", imageName: "cast_denji"),
                    Character(name: "蕾潔 Reze", role: "神秘少女", actor: "CV.上田麗奈", imageName: "cast_reze"),
                    Character(name: "真紀真 Makima", role: "淀治的上司", actor: "CV.楠木燈", imageName: "cast_makima"),
                    Character(name: "早川秋 Aki", role: "淀治的前輩", actor: "CV.坂田將吾", imageName: "cast_aki"),
                    Character(name: "帕瓦 Power", role: "血之惡魔", actor: "CV.菲魯茲·藍", imageName: "cast_power")
                ],
                autoPlay: true,
                interval: 10.0
            )
        }
        .padding(16)
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.25), radius: 12, x: 0, y: 8)
    }

    // MARK: - 外部連結與分享
    private var linksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "連結與分享", icon: "link")

            HStack(spacing: 12) {
                Link(destination: URL(string: "https://www.youtube.com/watch?v=ttUwLaUr-a0")!) {
                    Label("預告片", systemImage: "play.rectangle.fill")
                        .padding(.vertical, 10)
                        .padding(.horizontal, 14)
                        .background(.ultraThinMaterial.opacity(0.6), in: Capsule())
                }

                Link(destination: URL(string: "https://chainsawman.dog/movie_reze/")!) {
                    Label("官網", systemImage: "safari")
                        .padding(.vertical, 10)
                        .padding(.horizontal, 14)
                        .background(.ultraThinMaterial.opacity(0.6), in: Capsule())
                }

                ShareLink(item: URL(string: "https://chainsawman.dog/movie_reze/")!) {
                    Label("分享", systemImage: "square.and.arrow.up")
                        .padding(.vertical, 10)
                        .padding(.horizontal, 14)
                        .background(.ultraThinMaterial.opacity(0.6), in: Capsule())
                }
            }
            .font(.headline)
            .foregroundStyle(.white)
        }
        .padding(16)
        .background(.ultraThinMaterial.opacity(0.5), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.25), radius: 12, x: 0, y: 8)
    }

    // MARK: - 頁尾
    private var footerSection: some View {
        VStack(spacing: 8) {
            Divider().overlay(Color.white.opacity(0.2))

            Text("本頁面僅作為 SwiftUI 作業練習使用，版權屬原權利人所有。\n01257150 劉耀升")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .padding(.top, 8)
    }

    // MARK: - 小標頭
    private func sectionHeader(title: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
            Text(title)
                .font(.title3.bold())
            Spacer()
        }
        .foregroundStyle(.white)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - 子視圖：資訊卡片
private struct InfoItem: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .frame(width: 30, height: 30)
                .foregroundStyle(.white)
                .padding(10)
                .background(
                    Circle().fill(
                        LinearGradient(
                            colors: [Color.purple.opacity(0.8), Color.indigo.opacity(0.8)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                Text(value)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(.ultraThinMaterial.opacity(0.6), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

// MARK: - 子視圖：手動預覽跑馬燈
private struct PreviewCarousel: View {
    let images: [String]
    @State private var index: Int = 0

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                // 主圖
                Image(images[safe: index] ?? images.first ?? "")
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.25), radius: 8, x: 0, y: 6)
                    .accessibilityLabel(Text("電影預覽圖 第 \(index + 1) 張，共 \(images.count) 張"))

                // 左右切換按鈕
                HStack {
                    Button(action: previous) {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.95))
                            .shadow(radius: 2)
                            .padding(8)
                            .background(.ultraThinMaterial.opacity(0.6), in: Circle())
                    }
                    .accessibilityLabel("上一張")

                    Spacer()

                    Button(action: next) {
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.95))
                            .shadow(radius: 2)
                            .padding(8)
                            .background(.ultraThinMaterial.opacity(0.6), in: Circle())
                    }
                    .accessibilityLabel("下一張")
                }
                .padding(.horizontal, 6)
            }
            .animation(.easeInOut, value: index)

            // 頁點指示器
            HStack(spacing: 6) {
                ForEach(images.indices, id: \.self) { i in
                    Circle()
                        .fill(i == index ? Color.white : Color.white.opacity(0.35))
                        .frame(width: i == index ? 8 : 6, height: i == index ? 8 : 6)
                        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: index)
                        .accessibilityHidden(true)
                }
            }
        }
    }

    private func next() {
        guard !images.isEmpty else { return }
        withAnimation { index = (index + 1) % images.count }
    }

    private func previous() {
        guard !images.isEmpty else { return }
        withAnimation { index = (index - 1 + images.count) % images.count }
    }
}

// MARK: - 角色資料模型
private struct Character: Identifiable {
    let id = UUID()
    let name: String
    let role: String
    let actor: String
    let imageName: String
}

// MARK: - 子視圖：角色海報輪播
private struct CharacterCarousel: View {
    let characters: [Character]
    var autoPlay: Bool = true
    var interval: TimeInterval = 10.0 // 停留更久

    @State private var index: Int = 0

    var body: some View {
        VStack(spacing: 12) {
            TabView(selection: $index) {
                ForEach(characters.indices, id: \.self) { i in
                    CharacterPosterCard(character: characters[i])
                        .tag(i)
                        .padding(.horizontal, 2) // 讓左右陰影不被裁切
                }
            }
            // 隱藏預設頁點，改用自訂以免和卡片文字重疊
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 420)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            // 自訂頁點（放在卡片外，不會重疊）
            HStack(spacing: 6) {
                ForEach(characters.indices, id: \.self) { i in
                    Circle()
                        .fill(i == index ? Color.white : Color.white.opacity(0.35))
                        .frame(width: i == index ? 8 : 6, height: i == index ? 8 : 6)
                        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: index)
                        .accessibilityHidden(true)
                }
            }
        }
        .task {
            guard autoPlay, characters.count > 1 else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(interval))
                withAnimation(.easeInOut) {
                    index = (index + 1) % characters.count
                }
            }
        }
    }
}

// MARK: - 子視圖：角色海報卡片（不裁切）
private struct CharacterPosterCard: View {
    let character: Character

    var body: some View {
        // 使用 scaledToFit，避免任何裁切；高度固定，寬度自動等比例
        let corner: CGFloat = 16

        Image(character.imageName)
            .resizable()
            .scaledToFit() // 不裁切
            .frame(height: 420)
            // 底部漸層（與文字）都疊在圖片自身上，避免受外層尺寸影響
            .overlay(alignment: .bottom) {
                LinearGradient(
                    colors: [Color.black.opacity(0.0), Color.black.opacity(0.75)],
                    startPoint: .center,
                    endPoint: .bottom
                )
                .frame(height: 150)
                .allowsHitTesting(false)
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(character.name)
                        .font(.title2.weight(.bold))
                    Text("\(character.role) · \(character.actor)")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .foregroundStyle(.white)
                .padding(14)
            }
            .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 8)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(character.name)，\(character.role)，\(character.actor)")
    }
}

// MARK: - 安全下標輔助（避免索引越界）
private extension Array {
    subscript(safe index: Int) -> Element? {
        guard indices.contains(index) else { return nil }
        return self[index]
    }
}

// MARK: - 輕量 BGM 播放器（尊重靜音鍵、可循環、支援靜音切換）
private final class BGMPlayer {
    private var player: AVAudioPlayer?
    private let filename: String
    private let fileExtension: String
    private let baseVolume: Float
    private let loop: Bool

    init(filename: String, fileExtension: String = "mp3", volume: Float = 0.3, loop: Bool = true) {
        self.filename = filename
        self.fileExtension = fileExtension
        self.baseVolume = volume
        self.loop = loop
    }

    private func configureSession() throws {
        let session = AVAudioSession.sharedInstance()
        // .ambient 會尊重靜音鍵；.mixWithOthers 讓它不會打斷其他音訊
        try session.setCategory(.ambient, options: [.mixWithOthers])
        try session.setActive(true)
    }

    private func loadIfNeeded() {
        guard player == nil else { return }
        guard let url = Bundle.main.url(forResource: filename, withExtension: fileExtension) else {
            print("BGMPlayer: 找不到資源 \(filename).\(fileExtension)")
            return
        }
        do {
            let p = try AVAudioPlayer(contentsOf: url)
            p.numberOfLoops = loop ? -1 : 0
            p.volume = baseVolume
            p.prepareToPlay()
            self.player = p
        } catch {
            print("BGMPlayer: 無法載入音訊 - \(error)")
        }
    }

    func play() {
        loadIfNeeded()
        do { try configureSession() } catch { print("BGMPlayer: 音訊工作階段錯誤 - \(error)") }
        player?.play()
    }

    func pause() {
        player?.pause()
    }

    func stop() {
        player?.stop()
        player?.currentTime = 0
        // 讓其他音訊恢復
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    }

    func setMuted(_ muted: Bool) {
        loadIfNeeded()
        player?.volume = muted ? 0.0 : baseVolume
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark) // 預覽用：本頁以深色設計為主
}
