import UIKit
import SwiftUI
import PhotosUI

struct MineView: View {

    @EnvironmentObject private var session: SessionStore

    var switchToFiles: () -> Void = {}

    @State private var showSettings = false
    @State private var showTrash = false
    @State private var showTheme = false
    @State private var showLogoutConfirm = false
    @State private var showAccountSwitch = false
    @State private var avatarImage: UIImage?
    @State private var photoPickerItem: PhotosPickerItem?
    // 账号 ID 长按昵称：仅影响本机页面展示，底层账号 ID / 已保存账号列表均不变
    @State private var showNicknameMenu = false
    @State private var showNicknameInput = false
    @State private var nicknameDraft = ""
    @State private var customNickname: String? = nil

    var body: some View {
        VStack(spacing: 0) {
            MDTopAppBar(title: "我的",
                       subtitle: "清风网盘 \(AppSettings.appVersion)",
                       trailing: AnyView(MDIconButton(icon: "gearshape") { showSettings = true }))

            ScrollView {
                VStack(spacing: 14) {
                    profileCard
                    storageCard
                    entryCard
                    logoutCard
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 28)
            }
            .refreshable { await session.refreshProfile() }
        }
        .background(MD3.background.ignoresSafeArea())
        .sheet(isPresented: $showSettings) {
            SettingsView().environmentObject(session)
        }
        .sheet(isPresented: $showTrash) {
            TrashView()
        }
        .sheet(isPresented: $showTheme) {
            ThemeView()
        }
        // 退出登录确认：系统原生居中弹窗（与设置页退出登录一致）
        .alert("退出登录", isPresented: $showLogoutConfirm) {
            Button("退出", role: .destructive) { session.logout() }
            Button("取消", role: .cancel) {}
        } message: {
            Text("退出后需要重新输入账号密码")
        }
        .sheet(isPresented: $showAccountSwitch) {
            AccountSwitchSheet().environmentObject(session)
        }
        // 账号 ID 长按菜单：昵称 / 还原 / 取消（系统居中弹窗）
        .alert("账号昵称", isPresented: $showNicknameMenu) {
            Button("更改") {
                nicknameDraft = customNickname ?? ""
                // 稍延迟弹出输入框，避免两个系统弹窗同时 present 冲突
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    showNicknameInput = true
                }
            }
            Button("还原") { customNickname = nil }
            Button("取消", role: .cancel) {}
        }
        .alert("昵称", isPresented: $showNicknameInput) {
            TextField("请输入昵称", text: $nicknameDraft)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
            Button("确定") {
                let n = nicknameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                customNickname = n.isEmpty ? nil : n
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("修改本机页面展示昵称")
        }
        .onChange(of: photoPickerItem) { newValue in
            Task {
                if let data = try? await newValue?.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    avatarImage = image
                    saveAvatar(image)
                }
            }
        }
        .onAppear {
            loadAvatar()
        }
    }

    private var profileCard: some View {
        MDCard(radius: MD3.radiusExtraLarge, padding: 18) {
            HStack(spacing: 14) {
                // 头像（可点击更换）+ 右下角切换账号角标
                PhotosPicker(selection: $photoPickerItem, matching: .images) {
                    ZStack {
                        if let avatarImage = avatarImage {
                            Image(uiImage: avatarImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 60, height: 60)
                                .clipShape(Circle())
                        } else {
                            Circle()
                                .fill(MD3.primaryContainer)
                                .frame(width: 60, height: 60)
                            Text(avatarLetter)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundStyle(MD3.onPrimaryContainer)
                        }
                    }
                    // 与主题呼应的彩色渐变描边
                    .padding(2.5)
                    .background(
                        Circle().fill(
                            LinearGradient(
                                colors: [MD3.primary, AppPalette.brandPurpleDeep, AppPalette.lake],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                    )
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 5) {
                    Text(displayName)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(MD3.onSurface)
                        .lineLimit(1)
                        // 长按账号 ID 弹出系统菜单（昵称/还原/取消），与账号行按压观感一致
                        .contentShape(Rectangle())
                        .onLongPressGesture(minimumDuration: 0.5) {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            showNicknameMenu = true
                        }
                    Text(session.me.tierName)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(MD3.onPrimaryContainer)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 4)
                        .background(MD3.tierBadgeBackground(session.me.tierName))
                        .clipShape(Capsule())
                }
                Spacer(minLength: 0)
                // 切换账号按钮（原升级按钮的位置）
                Button {
                    showAccountSwitch = true
                } label: {
                    VStack(spacing: 2) {
                        Image(systemName: "person.2.fill")
                            .font(.system(size: 13, weight: .bold))
                        Text("切换")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(MD3.primary)
                    .frame(width: 48, height: 48)
                    .background(MD3.surfaceContainerHigh)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("切换账号")
            }
        }
    }

    /// 页面展示名：自定义昵称优先，未设置时用原始账号 ID。
    /// 仅作用于本页展示，不写回 session / AppSettings，切换账号列表始终显示原始 ID。
    private var displayName: String {
        if let n = customNickname, !n.isEmpty { return n }
        return session.me.username.isEmpty ? AppSettings.username : session.me.username
    }

    private var avatarLetter: String {
        let name = displayName
        return name.isEmpty ? "?" : String(name.prefix(1)).uppercased()
    }

    // 头像存储
    private func saveAvatar(_ image: UIImage) {
        if let data = image.jpegData(compressionQuality: 0.8) {
            UserDefaults.standard.set(data, forKey: "custom_avatar")
        }
    }

    private func loadAvatar() {
        if let data = UserDefaults.standard.data(forKey: "custom_avatar"),
           let image = UIImage(data: data) {
            avatarImage = image
        }
    }

    private var storageCard: some View {
        MDCard(padding: 18) {
            HStack(spacing: 18) {
                ZStack {
                    RingProgress(fraction: session.me.fraction,
                                 lineWidth: 9,
                                 tint: AppPalette.lake,
                                 track: AppPalette.paleGray)
                        .frame(width: 78, height: 78)
                    Text("\(session.me.percent)%")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(MD3.onSurface)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text("已用 \(ByteText.string(session.me.usedBytes))")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(MD3.onSurface)
                    Text("总空间 \(ByteText.string(session.me.quotaBytes))")
                        .font(.system(size: 12))
                        .foregroundStyle(MD3.onSurfaceVariant)
                    Text("剩余 \(ByteText.string(max(0, session.me.quotaBytes - session.me.usedBytes)))")
                        .font(.system(size: 12))
                        .foregroundStyle(MD3.onSurfaceVariant)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var entryCard: some View {
        MDCard(padding: 0) {
            VStack(spacing: 0) {
                // 次要按钮统一浅灰底 + 对应功能色小色标（退出登录仍保持红色警示）
                let allFiles = AppPalette.fileTint("image")
                let trash = AppPalette.fileTint("zip")
                let theme = AppPalette.fileTint("audio")
                let settings = AppPalette.fileTint("doc")
                MDRow(icon: "folder",
                      iconTint: allFiles.foreground, iconBackground: AppPalette.subtleButtonBg,
                      title: "全部文件") { switchToFiles() }
                Divider().overlay(AppPalette.hairline)
                MDRow(icon: "trash",
                      iconTint: trash.foreground, iconBackground: AppPalette.subtleButtonBg,
                      title: "回收站") { showTrash = true }
                Divider().overlay(AppPalette.hairline)
                MDRow(icon: "paintbrush",
                      iconTint: theme.foreground, iconBackground: AppPalette.subtleButtonBg,
                      title: "主题") { showTheme = true }
                Divider().overlay(AppPalette.hairline)
                MDRow(icon: "gearshape",
                      iconTint: settings.foreground, iconBackground: AppPalette.subtleButtonBg,
                      title: "设置") { showSettings = true }
            }
        }
    }

    private var logoutCard: some View {
        MDCard(padding: 0) {
            MDRow(icon: "rectangle.portrait.and.arrow.right",
                  iconTint: MD3.error,
                  iconBackground: MD3.errorContainer,
                  title: "退出登录",
                  showsChevron: false,
                  tint: MD3.error) {
                showLogoutConfirm = true
            }
        }
    }
}
