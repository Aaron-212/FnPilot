import AppKit
import SwiftUI

struct MenuBarView: View {
    private static let windowWidth: CGFloat = 240
    private static let iconSize: CGFloat = 16

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openWindow) private var openWindow
    @Environment(FunctionKeyModeController.self) private var modeController

    var body: some View {
        @Bindable var modeController = modeController

        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(verbatim: "FnPilot")
                    .font(.headline)

                Spacer()

                Label(
                    modeController.currentMode.title,
                    systemImage: modeController.currentMode.systemImageName
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .accessibilityLabel("Current mode: \(modeController.currentMode.title)")
            }

            Divider()

            HStack {
                Label {
                    Text(currentTargetName)
                        .font(.subheadline)
                        .foregroundStyle(hasFrontmostTarget ? .primary : .secondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                } icon: {
                    ForegroundTargetIcon(target: modeController.frontmostTarget, size: Self.iconSize)
                }
                
                Spacer()

                Picker(currentTargetName, selection: currentTargetMode) {
                    ForEach(ApplicationFunctionKeyMode.allCases) { mode in
                        Label(mode.title, systemImage: mode.systemImageName)
                            .labelStyle(.iconOnly)
                            .tag(mode)
                            .help(mode.title)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .disabled(!hasFrontmostTarget)
            }

            HStack {
                Label {
                    Text("Global mode")
                        .font(.subheadline)
                } icon: {
                    Image(systemName: "macwindow.on.rectangle")
                        .frame(width: Self.iconSize, height: Self.iconSize)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()

                Picker("Global mode", selection: $modeController.globalMode) {
                    ForEach(FunctionKeyMode.allCases) { mode in
                        Label(mode.title, systemImage: mode.systemImageName)
                            .labelStyle(.iconOnly)
                            .tag(mode)
                            .help(mode.title)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }

            Divider()

            HStack {
                Button("Open Settings", systemImage: "gear", action: showSettings)
                    .keyboardShortcut(",", modifiers: .command)

                Spacer()

                Button("Quit", systemImage: "power", action: quit)
                    .keyboardShortcut("q", modifiers: .command)
            }
            .buttonStyle(.accessoryBar)
        }
        .padding(12)
        .frame(width: Self.windowWidth)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var hasFrontmostTarget: Bool {
        modeController.frontmostTarget != nil
    }

    private var currentTargetName: String {
        modeController.frontmostTarget?.displayName ?? String(localized: "No Foreground Target")
    }

    private var currentTargetMode: Binding<ApplicationFunctionKeyMode> {
        Binding {
            modeController.currentTargetMode
        } set: { mode in
            modeController.setCurrentTargetMode(mode)
        }
    }

    private func showSettings() {
        dismiss()
        NSApp.activate()
        openWindow(id: FnPilotApp.settingsWindowID)
    }

    private func quit() {
        NSApp.terminate(nil)
    }
}

private struct ForegroundTargetIcon: View {
    let target: ForegroundTarget?
    let size: CGFloat

    var body: some View {
        if let image = target?.icon {
            Image(nsImage: image)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
        } else if case .executablePath = target?.id {
            Image(systemName: "terminal")
                .frame(width: size, height: size)
                .foregroundStyle(.secondary)
        } else {
            Image(systemName: "app")
                .frame(width: size, height: size)
                .foregroundStyle(.secondary)
        }
    }
}
