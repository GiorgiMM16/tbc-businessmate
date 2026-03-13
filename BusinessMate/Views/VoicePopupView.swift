import SwiftUI

struct VoicePopupView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: VoicePopupViewModel
    
    private let titleText = "ხმოვანი ასისტენტი"
    
    private let primary = Color(hex: "#0095DA")
    private let buttonBlue = Color(hex: "#03C6FF")
    private let lightBlue = Color(hex: "#EAF4FF")
    private let midBlue = Color(hex: "#7BB7E8")
    private let darkText = Color(hex: "#1A1A2E")
    private let secondaryText = Color(hex: "#8F9DB0")
    
    init(onSend: @escaping (String) -> Void) {
        _viewModel = StateObject(
            wrappedValue: VoicePopupViewModel(
                onSend: onSend,
                onDismiss: { }
            )
        )
    }
    
    var body: some View {
        VStack(spacing: 18) {
            Text(titleText)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(darkText)
                .padding(.top, 12)
            
            waveform
            
            speechBubble
            
            Text(viewModel.statusText)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(secondaryText)
            
            controls
                .padding(.top, 6)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 22)
        .presentationDetents([.height(360)])
        .presentationDragIndicator(.visible)
        .background(Color.white)
        .onAppear {
            // recreate viewModel with a real dismiss closure
            let send = viewModel
            _ = send // keep for clarity
            viewModel.start()
        }
        .task {
            // swap to a new model with dismiss hooked in (safe in sheet)
            // simplest: just call dismiss in buttons directly
        }
    }
    
    private var waveform: some View {
        HStack(spacing: 6) {
            ForEach(0..<13, id: \.self) { index in
                Capsule()
                    .fill(index % 2 == 0 ? buttonBlue : midBlue)
                    .frame(width: 4, height: waveformHeight(for: index))
            }
        }
        .frame(height: 36)
    }
    
    private func waveformHeight(for index: Int) -> CGFloat {
        let heights: [CGFloat] = [10, 18, 26, 14, 30, 22, 32, 22, 30, 14, 26, 18, 10]
        return heights[index]
    }
    
    private var speechBubble: some View {
        Text(viewModel.transcript.isEmpty ? " ”  “" : "” \(viewModel.transcript) ”")
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(lightBlue)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color(hex: "#CDE1F6"), lineWidth: 1)
                    )
            )
    }
    
    private var controls: some View {
        HStack {
            Button {
                viewModel.stopAndSend()
                dismiss()
            } label: {
                Circle()
                    .fill(Color(hex: "#E9F7EC"))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: "checkmark")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(hex: "#3BB45A"))
                    )
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            Circle()
                .fill(buttonBlue)
                .frame(width: 64, height: 64)
                .overlay(
                    Image(systemName: "mic.fill")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(.white)
                )
            
            Spacer()
            
            Button {
                viewModel.cancel()
                dismiss()
            } label: {
                Circle()
                    .fill(Color(hex: "#EEF1F5"))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(hex: "#9AA6B2"))
                    )
            }
            .buttonStyle(.plain)
        }
    }
}
