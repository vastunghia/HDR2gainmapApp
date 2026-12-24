import SwiftUI
import AppKit

/// Shown when an export ends: how many images were written and where, and only the ones that need
/// attention, each with its reason.
struct ExportSummaryView: View {
    let results: ExportResults
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 14) {
                Image(systemName: symbol.name)
                    .font(.system(size: 30))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(symbol.mark, symbol.color)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.title3.weight(.semibold))
                    if let folder = results.exported.first?.deletingLastPathComponent().lastPathComponent {
                        Text("Saved in “\(folder)”")
                            .font(.callout)
                            .foregroundStyle(Color.detailText)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)

            if !results.issues.isEmpty { issueList }

            HStack {
                Spacer()
                if !results.exported.isEmpty {
                    Button("Show in Finder") {
                        NSWorkspace.shared.activateFileViewerSelecting(results.exported)
                        dismiss()
                    }
                }
                Button("Done") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: results.issues.isEmpty ? 420 : 480)
        .onExitCommand { dismiss() }
    }

    private var title: String {
        let done = results.exported.count, total = results.total
        let count: String
        if done == 0 {
            count = total == 1 ? "Image not exported" : "No images exported"
        } else if done == total {
            count = done == 1 ? "Image exported" : "\(done) images exported"
        } else {
            count = "\(done) of \(total) images exported"
        }
        return results.cancelled ? "Export stopped: \(count.prefix(1).lowercased() + count.dropFirst())" : count
    }

    private var symbol: (name: String, mark: Color, color: Color) {
        results.issues.isEmpty && !results.cancelled
            ? ("checkmark.circle.fill", .white, .green)
            : ("exclamationmark.triangle.fill", .black, .orange)
    }

    /// As tall as its content, up to about five images; then it scrolls.
    private var issueList: some View {
        ViewThatFits(in: .vertical) {
            issueRows
            ScrollView { issueRows }
        }
        .frame(maxHeight: 280)
        .fixedSize(horizontal: false, vertical: true)
        .background(RoundedRectangle(cornerRadius: 7).fill(Color(nsColor: .controlBackgroundColor)))
        .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(Color(nsColor: .separatorColor)))
    }

    private var issueRows: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(results.issues) { issue in
                if issue.id != results.issues.first?.id { Divider() }
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(issue.fileName).fontWeight(.medium)
                        Text(issue.reason)
                            .font(.callout)
                            .foregroundStyle(Color.detailText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
    }
}

#Preview {
    ExportSummaryView(results: ExportResults(
        total: 4,
        exported: [URL(fileURLWithPath: "/tmp/Oman/a.heic")],
        issues: [.init(fileName: "b.png", reason: "Not exported: it is not an HDR image (PQ or HLG).")]
    ))
}
