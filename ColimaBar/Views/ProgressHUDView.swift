import SwiftUI
import AppKit

struct ProgressHUDView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Group {
            if let op = appState.runningOperation {
                OperationCard(operation: op)
            } else {
                IdleCard()
            }
        }
        .padding(16)
        .frame(minWidth: 440, idealWidth: 480, maxWidth: 640)
    }
}

private struct OperationCard: View {
    @ObservedObject var operation: RunningOperation
    @State private var showLog = false
    @Environment(\.dismissWindow) private var dismissWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            latestLineBox
            DisclosureGroup(isExpanded: $showLog) {
                logView
            } label: {
                HStack(spacing: 8) {
                    Text("Log · \(operation.lines.count) line\(operation.lines.count == 1 ? "" : "s")")
                        .font(.caption)
                    Spacer()
                    Button {
                        copyLog()
                    } label: {
                        Label("Copy", systemImage: "doc.on.doc")
                            .labelStyle(.titleAndIcon)
                            .font(.caption)
                    }
                    .buttonStyle(.borderless)
                    .disabled(operation.lines.isEmpty)
                    .help("Copy the full log to the clipboard")
                }
            }
        }
    }

    private func copyLog() {
        let text = operation.lines.joined(separator: "\n")
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }

    private var header: some View {
        HStack(spacing: 10) {
            statusIcon
                .frame(width: 22, height: 22)
            VStack(alignment: .leading, spacing: 1) {
                Text("\(operation.action) \(operation.profileName)")
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if !operation.isRunning {
                Button("Close") { dismissWindow() }
                    .keyboardShortcut(.defaultAction)
            }
        }
    }

    @ViewBuilder
    private var statusIcon: some View {
        switch operation.state {
        case .running:
            ProgressView().controlSize(.small)
        case .succeeded:
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .imageScale(.large)
        case .failed:
            Image(systemName: "xmark.octagon.fill")
                .foregroundStyle(.red)
                .imageScale(.large)
        }
    }

    private var subtitle: String {
        switch operation.state {
        case .running:
            return "Running · \(elapsed)"
        case .succeeded:
            return "Completed in \(elapsed)"
        case .failed(let msg):
            return msg
        }
    }

    private var elapsed: String {
        let secs = Int(Date().timeIntervalSince(operation.startedAt))
        if secs < 60 { return "\(secs)s" }
        return "\(secs / 60)m \(secs % 60)s"
    }

    private var latestLineBox: some View {
        Text(operation.latestLine)
            .font(.system(.body, design: .monospaced))
            .foregroundStyle(.primary)
            .lineLimit(1)
            .truncationMode(.tail)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(Color.gray.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private var logView: some View {
        // Single Text so ⌘A and drag-select span all lines. Anchor at the
        // bottom via a zero-height marker after the text.
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(operation.lines.joined(separator: "\n"))
                        .font(.system(.caption, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Color.clear.frame(height: 0).id("log-bottom")
                }
                .padding(8)
            }
            .frame(height: 220)
            .background(Color.gray.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .onChange(of: operation.lines.count) { _, count in
                guard count > 0 else { return }
                withAnimation(.easeOut(duration: 0.15)) {
                    proxy.scrollTo("log-bottom", anchor: .bottom)
                }
            }
            .onAppear {
                guard operation.lines.count > 0 else { return }
                proxy.scrollTo("log-bottom", anchor: .bottom)
            }
        }
    }
}

private struct IdleCard: View {
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "moon.zzz")
                .foregroundStyle(.secondary)
                .imageScale(.large)
            Text("No colima operation running")
                .foregroundStyle(.secondary)
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
    }
}
