import SwiftUI
import UIKit

/// Copies the numbered reading to the clipboard and briefly shows "Copied".
/// Disabled while the draw is empty.
struct CopyReadingButton: View {
    var fullWidth = false

    @Environment(DrawViewModel.self) private var draw
    @State private var didCopy = false

    var body: some View {
        Button {
            UIPasteboard.general.string = draw.readingText
            didCopy = true
            AccessibilityNotification.Announcement("Reading copied").post()
        } label: {
            Label(didCopy ? "Copied" : "Copy Reading", systemImage: didCopy ? "checkmark" : "doc.on.doc")
                .contentTransition(.symbolEffect(.replace))
                .frame(maxWidth: fullWidth ? .infinity : nil)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(fullWidth ? .large : .regular)
        .disabled(draw.isEmpty)
        .animation(.default, value: didCopy)
        .sensoryFeedback(.success, trigger: didCopy) { _, copied in copied }
        .task(id: didCopy) {
            guard didCopy else { return }
            try? await Task.sleep(for: .seconds(1.5))
            didCopy = false
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        CopyReadingButton()
        CopyReadingButton(fullWidth: true)
    }
    .padding()
    .environment(DrawViewModel.preview)
}

#Preview("Dark / empty draw") {
    VStack(spacing: 20) {
        CopyReadingButton(fullWidth: true)
            .environment(DrawViewModel.preview)
        CopyReadingButton(fullWidth: true)
            .environment(DrawViewModel())
    }
    .padding()
    .preferredColorScheme(.dark)
}
