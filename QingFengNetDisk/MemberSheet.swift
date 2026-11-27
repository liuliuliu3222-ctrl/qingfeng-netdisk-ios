import SwiftUI

struct MemberSheet: View {

    @EnvironmentObject private var session: SessionStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            MDTopAppBar(title: "会员中心",
                       subtitle: "升级会员请联系管理员",
                       showsBack: true,
                       onBack: { dismiss() })

            ScrollView {
                VStack(spacing: 14) {
                    currentCard
                    tiersCard
                    Text("等级与配额由服务端下发，本地不做缓存修改。")
                        .font(.system(size: 11))
                        .foregroundStyle(MD3.onSurfaceVariant.opacity(0.8))
                        .padding(.horizontal, 4)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 36)
            }
        }
        .background(MD3.background.ignoresSafeArea())
        .task { await refreshAll() }
    }

    // MARK: 当前状态

    private var currentCard: some View {
        MDCard(radius: MD3.radiusExtraLarge, padding: 18) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("当前等级：\(session.me.tierName)")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(MD3.onSurface)
                    Spacer()
                    if session.me.isAdmin {
                        Text("管理员")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(MD3.onPrimaryContainer)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(MD3.primaryContainer)
                            .clipShape(Capsule())
                    }
                }
                Text("已用 \(ByteText.string(session.me.usedBytes)) / \(ByteText.string(session.me.quotaBytes))")
                    .font(.system(size: 12))
                    .foregroundStyle(MD3.onSurfaceVariant)
                ProgressView(value: session.me.fraction)
                    .tint(MD3.primary)
            }
        }
    }

    private var tiersCard: some View {
        MDCard(padding: 0) {
            VStack(spacing: 0) {
                if session.me.tiers.isEmpty {
                    Text("（暂无等级信息）")
                        .font(.system(size: 13))
                        .foregroundStyle(MD3.onSurfaceVariant)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                } else {
                    ForEach(Array(session.me.tiers.enumerated()), id: \.element.id) { index, tier in
                        // 等级名与「当前」保持原有左右位置不变，仅做垂直居中对齐
                        HStack(alignment: .center, spacing: 12) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(tier.name)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(MD3.onSurface)
                            }
                            Spacer()
                            if tier.name == session.me.tierName {
                                Text("当前")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(MD3.primary)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)

                        if index < session.me.tiers.count - 1 {
                            // 去掉图标后分隔线与等级名文字左对齐
                            Divider().overlay(MD3.outlineVariant).padding(.leading, 16)
                        }
                    }
                }
            }
        }
    }

    // MARK: 动作

    private func refreshAll() async {
        await session.refreshProfile()
    }
}
