#if os(iOS) && !targetEnvironment(macCatalyst)
import ActivityKit
import SwiftUI
import WidgetKit

private enum WidgetObsidian {
    static let background = Color(red: 15.0 / 255.0, green: 19.0 / 255.0, blue: 27.0 / 255.0)
    static let accentBlue = Color(red: 10.0 / 255.0, green: 132.0 / 255.0, blue: 255.0 / 255.0)
    static let accentBlueSoft = Color(red: 102.0 / 255.0, green: 178.0 / 255.0, blue: 255.0 / 255.0)
    static let runningGreen = Color(red: 52.0 / 255.0, green: 199.0 / 255.0, blue: 89.0 / 255.0)
    static let warningAmber = Color(red: 255.0 / 255.0, green: 159.0 / 255.0, blue: 10.0 / 255.0)
}

@main
struct ProjectionWidget: Widget {
    private func label(_ phase: ProjectionActivity.Phase) -> LocalizedStringKey {
        switch phase {
        case .battery: "电池状态"
        case .connecting: "正在连接仪表"
        case .video: "CarPlay 投屏中"
        case .reconnecting: "正在重连仪表"
        }
    }

    private func accent(_ phase: ProjectionActivity.Phase) -> Color {
        switch phase {
        case .video: WidgetObsidian.runningGreen
        case .connecting: WidgetObsidian.accentBlueSoft
        case .reconnecting: WidgetObsidian.warningAmber
        case .battery: WidgetObsidian.accentBlue
        }
    }

    @ViewBuilder
    private func batteryDetails(_ context: ActivityViewContext<ProjectionActivity>) -> some View {
        if context.state.showsBattery {
            if context.isStale || context.state.battery.isEmpty {
                Text("等待电池数据").font(.caption).foregroundColor(.secondary)
            } else {
                Text(context.state.battery.joined(separator: " · "))
                    .font(.caption)
                    .foregroundColor(WidgetObsidian.accentBlueSoft)
            }
        }
    }

    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ProjectionActivity.self) { context in
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(accent(context.state.phase).opacity(0.18))
                        .frame(width: 40, height: 40)
                    Image(systemName: context.state.phase.symbol)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(accent(context.state.phase))
                }
                VStack(alignment: .leading, spacing: 3) {
                    if context.state.phase != .battery {
                        Text(context.attributes.output)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                    }
                    HStack(spacing: 5) {
                        Circle()
                            .fill(accent(context.state.phase))
                            .frame(width: 6, height: 6)
                        Text(label(context.state.phase))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(accent(context.state.phase))
                    }
                    batteryDetails(context)
                }
                Spacer(minLength: 8)
                if context.state.phase != .battery {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("本次骑行")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white.opacity(0.58))
                        Text(context.attributes.startedAt, style: .timer)
                            .font(.system(size: 17, weight: .bold, design: .monospaced))
                            .foregroundColor(WidgetObsidian.accentBlueSoft)
                            .monospacedDigit()
                            .multilineTextAlignment(.trailing)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .activityBackgroundTint(WidgetObsidian.background)
            .activitySystemActionForegroundColor(WidgetObsidian.accentBlueSoft)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 6) {
                        Image(systemName: context.state.phase.symbol)
                            .foregroundColor(accent(context.state.phase))
                        Text(context.state.phase == .battery ? "BurgerPlay" : context.attributes.output)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    if context.state.phase != .battery {
                        Text(context.attributes.startedAt, style: .timer)
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundColor(WidgetObsidian.accentBlueSoft)
                            .monospacedDigit()
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        HStack(spacing: 5) {
                            Circle()
                                .fill(accent(context.state.phase))
                                .frame(width: 6, height: 6)
                            Text(label(context.state.phase))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(accent(context.state.phase))
                        }
                        Spacer()
                        Text("满屏无黑边")
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    batteryDetails(context)
                }
            } compactLeading: {
                Image(systemName: context.state.phase.symbol)
                    .foregroundColor(accent(context.state.phase))
            } compactTrailing: {
                if !context.isStale, let battery = context.state.battery.first {
                    Text(battery)
                        .foregroundColor(WidgetObsidian.accentBlueSoft)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                } else if context.state.showsBattery {
                    Text("等待")
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                } else {
                    Text(context.attributes.startedAt, style: .timer)
                        .foregroundColor(WidgetObsidian.accentBlueSoft)
                        .monospacedDigit()
                        .frame(width: 46)
                }
            } minimal: {
                Image(systemName: context.state.phase.symbol)
                    .foregroundColor(accent(context.state.phase))
            }
            .keylineTint(WidgetObsidian.accentBlue)
        }
    }
}
#else
import SwiftUI
import WidgetKit

@main
struct ProjectionWidget: Widget {
    var body: some WidgetConfiguration { EmptyWidgetConfiguration() }
}
#endif
