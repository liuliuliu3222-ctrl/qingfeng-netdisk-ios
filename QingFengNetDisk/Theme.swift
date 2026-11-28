import UIKit
import SwiftUI

// MARK: - 色值工具

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        let red = Double((hex >> 16) & 0xFF) / 255
        let green = Double((hex >> 8) & 0xFF) / 255
        let blue = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }

    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { trait in
            UIColor(Color(hex: trait.userInterfaceStyle == .dark ? dark : light))
        })
    }
}

// MARK: - 主题系统：全局主色调（本地持久保存，实时生效）
//
// 7 套主题（默认紫 + 6 套浅色系），放在最上面的「默认」为紫色系主色，
// 统一只替换 MD3 的四个主色槽位（primary / onPrimary / primaryContainer / onPrimaryContainer）。
// 其余语义色（surface/background/error…）与页面布局、文字样式、图标形状全部保持不变。
// 切换主题时 ThemeStore 发布 revision，AppEntry 用 .id(revision) 触发整棵视图树重建，
// 所有主色位置即时刷新。全站多彩分层配色见 AppPalette（固定功能色，不随主题变化）。

enum AppTheme: String, CaseIterable, Identifiable {
    case standard     // 默认（紫色系主色）
    case bluePurple   // 浅蓝紫
    case clearGreen   // 浅清绿（原有软件主色）
    case skyBlue      // 浅天蓝
    case softPink     // 浅柔粉
    case warmYellow   // 浅暖黄
    case grayPurple   // 浅灰紫

    var id: String { rawValue }

    /// 主题展示名
    var name: String {
        switch self {
        case .standard:   return "默认"
        case .bluePurple: return "浅蓝紫"
        case .clearGreen: return "浅清绿"
        case .skyBlue:    return "浅天蓝"
        case .softPink:   return "浅柔粉"
        case .warmYellow: return "浅暖黄"
        case .grayPurple: return "浅灰紫"
        }
    }

    /// 选择页圆形色块（取该主题主色的浅色值）
    var swatch: Color {
        switch self {
        case .standard:   return Color(hex: 0x7B5FC7)
        case .bluePurple: return Color(hex: 0x6C63B8)
        case .clearGreen: return Color(hex: 0x2FAE7A)
        case .skyBlue:    return Color(hex: 0x3A9BD8)
        case .softPink:   return Color(hex: 0xE07EA6)
        case .warmYellow: return Color(hex: 0xE0A93C)
        case .grayPurple: return Color(hex: 0x8E7BA6)
        }
    }

    /// 该主题的四个主色槽位（浅/深两套，跟随系统外观自动适配）
    var primary: Color {
        switch self {
        case .standard:   return Color.adaptive(light: 0x7355C7, dark: 0xBBA7EF)
        case .bluePurple: return Color.adaptive(light: 0x6C63B8, dark: 0xB4A9E8)
        case .clearGreen: return Color.adaptive(light: 0x2FAE7A, dark: 0x6FD9AC)
        case .skyBlue:    return Color.adaptive(light: 0x3A9BD8, dark: 0x8FD2F5)
        case .softPink:   return Color.adaptive(light: 0xE07EA6, dark: 0xF4B4CD)
        case .warmYellow: return Color.adaptive(light: 0xC99427, dark: 0xE9C46A)
        case .grayPurple: return Color.adaptive(light: 0x8E7BA6, dark: 0xC6B6DE)
        }
    }

    var onPrimary: Color {
        switch self {
        case .standard:   return Color.adaptive(light: 0xFFFFFF, dark: 0x2A1C4D)
        case .bluePurple: return Color.adaptive(light: 0xFFFFFF, dark: 0x241E46)
        case .clearGreen: return Color.adaptive(light: 0xFFFFFF, dark: 0x00382A)
        case .skyBlue:    return Color.adaptive(light: 0xFFFFFF, dark: 0x082E42)
        case .softPink:   return Color.adaptive(light: 0xFFFFFF, dark: 0x48122A)
        case .warmYellow: return Color.adaptive(light: 0xFFFFFF, dark: 0x3A2B04)
        case .grayPurple: return Color.adaptive(light: 0xFFFFFF, dark: 0x2A2036)
        }
    }

    var primaryContainer: Color {
        switch self {
        case .standard:   return Color.adaptive(light: 0xEDE6FB, dark: 0x3A2C63)
        case .bluePurple: return Color.adaptive(light: 0xECE9FA, dark: 0x342C5C)
        case .clearGreen: return Color.adaptive(light: 0xE6F5EE, dark: 0x0F3D2E)
        case .skyBlue:    return Color.adaptive(light: 0xE5F3FC, dark: 0x10384F)
        case .softPink:   return Color.adaptive(light: 0xFCEAF1, dark: 0x571B36)
        case .warmYellow: return Color.adaptive(light: 0xFBF1DB, dark: 0x4B3A0B)
        case .grayPurple: return Color.adaptive(light: 0xF0ECF5, dark: 0x3B2F46)
        }
    }

    var onPrimaryContainer: Color {
        switch self {
        case .standard:   return Color.adaptive(light: 0x3B2A6B, dark: 0xE6DCFF)
        case .bluePurple: return Color.adaptive(light: 0x302662, dark: 0xDCD5FF)
        case .clearGreen: return Color.adaptive(light: 0x0F3D2E, dark: 0xD5F4E6)
        case .skyBlue:    return Color.adaptive(light: 0x0E3E5C, dark: 0xD4EAFB)
        case .softPink:   return Color.adaptive(light: 0x5C1B39, dark: 0xFBD9E7)
        case .warmYellow: return Color.adaptive(light: 0x4A3506, dark: 0xF7E5B2)
        case .grayPurple: return Color.adaptive(light: 0x3A2A45, dark: 0xE5DAED)
        }
    }
}

/// 主题状态单例：当前主题本地持久保存，切换时发布 revision 供根视图重建。
final class ThemeStore: ObservableObject {
    static let shared = ThemeStore()

    private static let themeKey = "app.theme.v1"
    @Published private(set) var current: AppTheme
    @Published private(set) var revision: Int = 0

    private init() {
        let saved = UserDefaults.standard.string(forKey: ThemeStore.themeKey) ?? ""
        // 默认主题为「默认」（紫色）；已删除的主题（如极致黑）或未知值命中 nil 时也回退到默认。
        current = AppTheme(rawValue: saved) ?? .standard
    }

    /// 选择主题：即时生效 + 本地持久保存 + 发布刷新信号
    func select(_ theme: AppTheme) {
        guard current != theme else { return }
        current = theme
        UserDefaults.standard.set(theme.rawValue, forKey: ThemeStore.themeKey)
        revision += 1
    }
}

// MARK: - Material Design 3 语义色板
// 取自原 APK res/values/colors.xml，并补充暗色映射

enum MD3 {
    // 四个主色槽位动态读取当前主题；其余语义色保持固定，不随主题变化。
    static var primary: Color { ThemeStore.shared.current.primary }
    static var onPrimary: Color { ThemeStore.shared.current.onPrimary }
    static var primaryContainer: Color { ThemeStore.shared.current.primaryContainer }
    static var onPrimaryContainer: Color { ThemeStore.shared.current.onPrimaryContainer }

    static let surface = Color.adaptive(light: 0xFFFFFF, dark: 0x121715)
    static let surfaceContainerLowest = Color.adaptive(light: 0xFFFFFF, dark: 0x0D1210)
    static let surfaceContainerLow = Color.adaptive(light: 0xF7F9F8, dark: 0x181F1C)
    static let surfaceContainer = Color.adaptive(light: 0xF2F5F3, dark: 0x1D2621)
    static let surfaceContainerHigh = Color.adaptive(light: 0xEBF0EC, dark: 0x242E29)
    static let surfaceContainerHighest = Color.adaptive(light: 0xE3E9E5, dark: 0x2B3631)
    static let background = Color.adaptive(light: 0xF5F7F6, dark: 0x0B0F0D)

    static let onSurface = Color.adaptive(light: 0x1F2D28, dark: 0xE3EAE6)
    static let onSurfaceVariant = Color.adaptive(light: 0x5C6B64, dark: 0xA7B4AE)
    static let outline = Color.adaptive(light: 0xB8C4BD, dark: 0x4C5952)
    static let outlineVariant = Color.adaptive(light: 0xE4EAE6, dark: 0x2F3A34)

    static let error = Color.adaptive(light: 0xE5533D, dark: 0xFFB4A6)
    static let errorContainer = Color.adaptive(light: 0xFDE7E3, dark: 0x5C1B12)
    static let onErrorContainer = Color.adaptive(light: 0x7A1C0E, dark: 0xFFDAD3)

    static var success: Color { primary }

    /// 等级标签「背景色」统一映射：文字颜色全部保持 MD3.onPrimaryContainer 不变，仅背景按等级区分。
    /// 首页存储卡片与「我的」页个人卡片共用本映射，保证两处底色完全一致。
    /// - 普通会员及其它：保持原有 primaryContainer 底色
    /// - 白银会员：浅银灰 / 黄金会员：浅金黄 / 管理员：浅紫 / 已封停：浅红 / 未授权：浅灰
    static func tierBadgeBackground(_ name: String) -> Color {
        if name.contains("管理员") { return Color.adaptive(light: 0xEDE7FA, dark: 0x3D2F5C) } // 浅紫
        if name.contains("开发者") { return Color.adaptive(light: 0xDCEEFB, dark: 0x23425C) } // 浅蓝
        if name.contains("封停")   { return errorContainer }                                   // 浅红
        if name.contains("未授权") { return Color.adaptive(light: 0xECECEE, dark: 0x333337) } // 浅灰
        if name.contains("黄金")   { return Color.adaptive(light: 0xFFF2C2, dark: 0x5A4A16) } // 浅金黄
        if name.contains("白银") || name.contains("银") {
            return Color.adaptive(light: 0xE7EAED, dark: 0x3A4045)                             // 浅银灰
        }
        return primaryContainer                                                                 // 普通会员：原底色
    }

    // 圆角与间距，遵循 MD3 shape scale
    static let radiusSmall: CGFloat = 8
    static let radiusMedium: CGFloat = 12
    static let radiusLarge: CGFloat = 16
    static let radiusExtraLarge: CGFloat = 28
}

// MARK: - 全站多彩分层配色（固定功能色，不随主题换肤变化）
//
// 打破单色单调感：各功能区域使用专属固定色，与主题主色（MD3.primary）解耦。
// 主题主色仅用于「底部导航选中态 / 输入框聚焦边框 / 头像渐变描边」等呼应位置。
enum AppPalette {
    // 首页顶部导航栏：柔和藏青
    static let navy = Color.adaptive(light: 0x2E4B7C, dark: 0x1C3055)
    static let onNavy = Color.white

    // 进度条 / 圆环：已用湖蓝、剩余浅灰
    static let lake = Color(hex: 0x2E9BD8)
    static let paleGray = Color.adaptive(light: 0xE7EBEF, dark: 0x39414A)

    // 暖橙（上传按钮 / 上传标签 / 去注册）
    static let warmOrange = Color(hex: 0xEE8A3C)
    // 明黄浅底（文件夹）
    static let folderYellow = Color.adaptive(light: 0xFFF3CC, dark: 0x5A4D1C)
    static let folderYellowFg = Color.adaptive(light: 0xB8901E, dark: 0xF0D878)
    // 柔和浅绿（添加新账号 / 完成态）
    static let softGreen = Color(hex: 0x3FB384)
    static let doneGreen = Color(hex: 0x2FAE7A)

    // 品牌紫（登录/主操作/账号图标 固定醒目紫，不随主题变化）
    static let brandPurple = Color(hex: 0x7355C7)
    static let brandPurpleDeep = Color(hex: 0x8E6FD6)
    // 极浅灰（列表分隔线）
    static let hairline = Color.adaptive(light: 0xF0F2F4, dark: 0x2C3238)
    // 次要按钮浅灰底（我的页功能入口 / 设置页缓存类按钮）：配对应功能色小色标
    static let subtleButtonBg = Color.adaptive(light: 0xF0F2F4, dark: 0x2C3238)
    // 浅色弱化（底部服务器信息）
    static let mutedInfo = Color.adaptive(light: 0xAEB6BE, dark: 0x6E767F)

    /// 文件类型专属小色标：返回 (浅底色, 同色系图标色)。
    /// - zip 浅紫 / audio 浅绿 / doc 浅橙 / video 浅红 / image 浅蓝 / folder 明黄
    static func fileTint(_ key: String) -> (background: Color, foreground: Color) {
        switch key {
        case "zip", "archive":
            return (Color.adaptive(light: 0xEEE7FB, dark: 0x3E3260),
                    Color.adaptive(light: 0x7B5FC7, dark: 0xC4B1F0))
        case "audio":
            return (Color.adaptive(light: 0xE3F5EA, dark: 0x1E4636),
                    Color.adaptive(light: 0x2FAE7A, dark: 0x7FDDB4))
        case "doc", "text", "pdf", "sheet", "document":
            return (Color.adaptive(light: 0xFDEBDB, dark: 0x513920),
                    Color.adaptive(light: 0xDD8636, dark: 0xF2BE8C))
        case "video":
            return (Color.adaptive(light: 0xFDE6E6, dark: 0x552A2A),
                    Color.adaptive(light: 0xDE5A5A, dark: 0xF3A0A0))
        case "image":
            return (Color.adaptive(light: 0xE1F1FB, dark: 0x1E3E52),
                    Color.adaptive(light: 0x2E9BD8, dark: 0x8ACFEF))
        case "folder":
            return (folderYellow, folderYellowFg)
        default:
            return (MD3.primaryContainer, MD3.primary)
        }
    }
}

// MARK: - 通用修饰

struct MDFill: ViewModifier {
    let color: Color
    let radius: CGFloat

    func body(content: Content) -> some View {
        content
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
}

extension View {
    func mdFill(_ color: Color, radius: CGFloat = MD3.radiusLarge) -> some View {
        modifier(MDFill(color: color, radius: radius))
    }
}

// MARK: - 按钮

struct MDPrimaryButton: View {
    let title: String
    var icon: String?
    var enabled: Bool = true
    /// 自定义按钮底色（如设置页/登录页固定醒目紫）；nil 时用主题主色
    var color: Color? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon).font(.system(size: 17, weight: .semibold))
                }
                Text(title).font(.system(size: 16, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .foregroundStyle(.white)
            .background(enabled ? (color ?? MD3.primary) : MD3.onSurfaceVariant.opacity(0.4))
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }
}

struct MDTextButton: View {
    let title: String
    var tint: Color = MD3.primary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(tint)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
        }
        .buttonStyle(.plain)
    }
}

struct MDIconButton: View {
    let icon: String
    var tint: Color = MD3.onSurfaceVariant
    var size: CGFloat = 20
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size, weight: .medium))
                .foregroundStyle(tint)
                .frame(width: 42, height: 42)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 卡片

struct MDCard<Content: View>: View {
    var color: Color = MD3.surface
    var radius: CGFloat = MD3.radiusLarge
    var padding: CGFloat = 16
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(MD3.outlineVariant, lineWidth: 1)
            )
    }
}

// MARK: - 顶部应用栏（MD3 TopAppBar）

struct MDTopAppBar: View {
    let title: String
    var subtitle: String?
    var showsBack: Bool = false
    var onBack: (() -> Void)?
    var trailing: AnyView?
    /// 自定义导航栏底色（如首页柔和藏青）；nil 时用主题背景
    var barColor: Color? = nil
    /// 自定义标题/副标题/返回箭头前景色（藏青底上用白色）
    var barForeground: Color? = nil

    var body: some View {
        HStack(spacing: 8) {
            if showsBack {
                MDIconButton(icon: "chevron.left", tint: barForeground ?? MD3.onSurface) {
                    onBack?()
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(barForeground ?? MD3.onSurface)
                if let subtitle = subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(barForeground?.opacity(0.8) ?? MD3.onSurfaceVariant)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 4)
            if let trailing = trailing { trailing }
        }
        .padding(.horizontal, showsBack ? 8 : 20)
        .padding(.top, 8)
        .padding(.bottom, 10)
        .background(barColor ?? MD3.background)
    }
}

// MARK: - 悬浮操作按钮（MD3 FAB）

struct MDFab: View {
    let icon: String
    var label: String?
    /// 自定义底色（如文件页上传暖橙）；nil 时用主题 primaryContainer
    var color: Color? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon).font(.system(size: 20, weight: .semibold))
                if let label = label {
                    Text(label).font(.system(size: 15, weight: .semibold))
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, label == nil ? 18 : 20)
            .frame(height: 56)
            .background(color ?? MD3.primaryContainer)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: (color ?? MD3.primaryContainer).opacity(0.30), radius: 10, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 环形进度（对应 RingView）

struct RingProgress: View {
    var fraction: Double
    var lineWidth: CGFloat = 10
    var tint: Color = MD3.primary
    var track: Color = MD3.surfaceContainerHighest

    var body: some View {
        ZStack {
            Circle()
                .stroke(track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(1, max(0, fraction)))
                .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.3), value: fraction)
        }
    }
}

// MARK: - 空状态

struct MDEmptyState: View {
    let icon: String
    let title: String
    var detail: String?
    /// 空状态图标描边色（浅彩色）；nil 时用默认灰色无描边
    var accent: Color? = nil

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                if let accent = accent {
                    Circle()
                        .stroke(accent.opacity(0.55), lineWidth: 1.5)
                        .frame(width: 72, height: 72)
                    Circle()
                        .fill(accent.opacity(0.10))
                        .frame(width: 72, height: 72)
                }
                Image(systemName: icon)
                    .font(.system(size: 40, weight: .light))
                    .foregroundStyle(accent ?? MD3.onSurfaceVariant.opacity(0.6))
            }
            .frame(height: 76)
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(MD3.onSurfaceVariant)
            if let detail = detail {
                Text(detail)
                    .font(.system(size: 12))
                    .foregroundStyle(MD3.onSurfaceVariant.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(32)
    }
}

// MARK: - 输入框（MD3 Outlined TextField）

struct MDTextField: View {
    let title: String
    @Binding var text: String
    var icon: String?
    var secure: Bool = false
    var keyboard: UIKeyboardType = .default
    var submitLabel: SubmitLabel = .done
    /// 聚焦时边框颜色（如登录页用户名浅蓝、密码浅绿）；nil 时用当前主题主色
    var focusTint: Color? = nil
    var onSubmit: (() -> Void)?

    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(MD3.onSurfaceVariant)
            HStack(spacing: 10) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundStyle(focused ? (focusTint ?? MD3.primary) : MD3.onSurfaceVariant)
                }
                Group {
                    if secure {
                        SecureField("", text: $text)
                    } else {
                        TextField("", text: $text)
                    }
                }
                .font(.system(size: 16))
                .foregroundStyle(MD3.onSurface)
                .keyboardType(keyboard)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .submitLabel(submitLabel)
                .focused($focused)
                .onSubmit { onSubmit?() }
            }
            .padding(.horizontal, 14)
            .frame(height: 52)
            .background(MD3.surfaceContainerLow)
            .clipShape(RoundedRectangle(cornerRadius: MD3.radiusMedium, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: MD3.radiusMedium, style: .continuous)
                    .stroke(focused ? (focusTint ?? MD3.primary) : MD3.outlineVariant,
                            lineWidth: focused ? 1.6 : 1)
            )
            .animation(.easeOut(duration: 0.15), value: focused)
        }
    }
}

// MARK: - Toast（iOS 无系统 Toast）

final class ToastCentre: ObservableObject {
    static let shared = ToastCentre()

    @Published private(set) var message: String?
    private var stamp = 0

    private init() {}

    /// 可在任意线程调用，内部切回主线程刷新
    func show(_ text: String?) {
        guard let text = text, !text.isEmpty else { return }
        DispatchQueue.main.async {
            self.message = text
            self.stamp += 1
            let current = self.stamp
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
                if self.stamp == current {
                    self.message = nil
                }
            }
        }
    }
}

/// 与应用品牌一致的提示条，替代原先的系统黑色 Toast。
/// 背景用当前主题主色、文字与图标用 onPrimary，深浅色自动适配；
/// 圆角、柔光阴影与全局 MD3 组件（主按钮、Chip）保持同一套规范。
struct MDToast: View {
    let message: String
    var icon: String = "info.circle.fill"

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
            Text(message)
                .font(.system(size: 14, weight: .semibold))
                .multilineTextAlignment(.leading)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .foregroundStyle(MD3.onPrimary)
        .padding(.horizontal, 18)
        .padding(.vertical, 13)
        .background(
            RoundedRectangle(cornerRadius: MD3.radiusLarge, style: .continuous)
                .fill(MD3.primary)
        )
        .shadow(color: MD3.primary.opacity(0.30), radius: 14, x: 0, y: 6)
        .padding(.horizontal, 28)
    }
}

struct ToastOverlay: View {
    @ObservedObject var centre = ToastCentre.shared

    var body: some View {
        VStack {
            Spacer()
            if let message = centre.message {
                MDToast(message: message)
                    .padding(.bottom, 96)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .animation(.easeOut(duration: 0.2), value: centre.message)
        .allowsHitTesting(false)
    }
}

// MARK: - 列表行

struct MDRow: View {
    let icon: String
    var iconTint: Color = MD3.onPrimaryContainer
    var iconBackground: Color = MD3.primaryContainer
    let title: String
    var subtitle: String?
    var trailingText: String?
    var showsChevron: Bool = true
    var tint: Color = MD3.onSurface
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(iconBackground)
                        .frame(width: 40, height: 40)
                    Image(systemName: icon)
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(iconTint)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(tint)
                    if let subtitle = subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.system(size: 12))
                            .foregroundStyle(MD3.onSurfaceVariant)
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 6)
                if let trailingText = trailingText {
                    Text(trailingText)
                        .font(.system(size: 13))
                        .foregroundStyle(MD3.onSurfaceVariant)
                }
                if showsChevron {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(MD3.onSurfaceVariant.opacity(0.7))
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 62)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 刷新图标（点击顺时针快速转一圈后停止）

/// 右上角刷新图标：点击后顺时针快速旋转恰好 360° 并停在原位（视觉等于没转），
/// 同时触发外部传入的原有刷新逻辑（不改动该逻辑本身）。
/// 角度只增不减：每次点击在上一圈基础上 +360°，永不归零，
/// 因此不会出现「转一圈后又反向转回来」的二次动画。
struct SpinningRefreshIcon: View {
    let tint: Color
    let size: CGFloat
    let hitSize: CGFloat
    let action: () -> Void

    @State private var turns: Double = 0
    @State private var spinning = false

    init(tint: Color = MD3.onSurfaceVariant,
         size: CGFloat = 20,
         hitSize: CGFloat = 42,
         action: @escaping () -> Void) {
        self.tint = tint
        self.size = size
        self.hitSize = hitSize
        self.action = action
    }

    var body: some View {
        Image(systemName: "arrow.clockwise")
            .font(.system(size: size, weight: .medium))
            .foregroundStyle(tint)
            .rotationEffect(.degrees(turns * 360))
            // 匀速转完这一圈（0.3s），到整圈角度后自然停止
            .animation(.linear(duration: 0.3), value: turns)
            .frame(width: hitSize, height: hitSize)
            .contentShape(Rectangle())
            .onTapGesture { start() }
    }

    private func start() {
        guard !spinning else { return }
        spinning = true
        // 触发原有刷新逻辑（保持不变）
        action()
        // 角度单调递增一整圈，永远向前转、停在原位，不做归零（避免反向回转）
        turns += 1
        Task {
            try? await Task.sleep(nanoseconds: 360_000_000)
            spinning = false
            // 转圈结束（刷新动画完成）给出触感反馈，四页共用组件自动生效
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
    }
}
