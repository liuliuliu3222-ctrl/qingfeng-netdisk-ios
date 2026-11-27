import UIKit
import SwiftUI

/// 主题选择页：全部浅色系配色，与软件清爽白底界面保持一致。
/// 选中颜色后即时全局换肤（按钮/标签/进度条/选中态/等级标签底色等主色位置），
/// 页面布局、文字样式、图标形状不变；选择本地持久保存，下次启动自动沿用。
struct ThemeView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var theme = ThemeStore.shared

    var body: some View {
        VStack(spacing: 0) {
            MDTopAppBar(
                title: "主题",
                subtitle: "选择你喜欢的主色调",
                showsBack: true,
                onBack: { dismiss() }
            )

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("主题配色")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(MD3.onSurfaceVariant)
                        .padding(.leading, 4)

                    MDCard(padding: 0) {
                        VStack(spacing: 0) {
                            ForEach(AppTheme.allCases) { item in
                                if item != AppTheme.allCases.first {
                                    Divider().overlay(MD3.outlineVariant)
                                }
                                themeRow(item)
                            }
                        }
                    }

                    Text("选中后立即应用到全应用，并自动保存，下次打开沿用上次选择。")
                        .font(.system(size: 12))
                        .foregroundStyle(MD3.onSurfaceVariant)
                        .padding(.horizontal, 4)
                        .padding(.top, 2)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 30)
            }
        }
        .background(MD3.background.ignoresSafeArea())
    }

    @ViewBuilder
    private func themeRow(_ item: AppTheme) -> some View {
        let selected = theme.current == item
        Button {
            theme.select(item)
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(item.swatch)
                        .frame(width: 28, height: 28)
                    if selected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                Text(item.name)
                    .font(.system(size: 15, weight: selected ? .semibold : .regular))
                    .foregroundStyle(MD3.onSurface)
                Spacer(minLength: 6)
                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(MD3.primary)
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
