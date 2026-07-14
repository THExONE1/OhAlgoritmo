import SwiftUI

struct VisualizationSettingsView: View {
    @Binding var searchTimeScale: Double
    @Binding var dotColor: Color
    let isTimeControlEnabled: Bool
    
    var body: some View {
        VStack (spacing: 0) {
            HStack(spacing: 12) {
                
                Image(systemName: "hare.fill")
                    .font(.caption2)
                    .foregroundStyle(.gray)
                
                Slider(value: $searchTimeScale, in: 0.35...3, step: 0.05)
                    .tint(.orangeSet)
                    .disabled(!isTimeControlEnabled)
                
                Text(searchTimeScale.formatted(.number.precision(.fractionLength(2))) + "×")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(.white)
                    .frame(width: 38, alignment: .trailing)
                
                Divider()
                    .overlay(.gray.opacity(0.45))
                    .padding(.vertical, 10)
                
                Text("DOT")
                    .font(.caption2)
                    .fontWeight(.light)
                    .foregroundStyle(.white)
                
                ColorPicker("Dot color", selection: $dotColor, supportsOpacity: false)
                    .labelsHidden()
                    .frame(width: 30)
            }
            .padding(.horizontal, 14)
            .frame(height: 48)
            .background(.black)
            .opacity(isTimeControlEnabled ? 1 : 0.72)
            .accessibilityElement(children: .contain)
            
            Rectangle()
                .frame(height: 40)
                
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

#Preview {
    VisualizationSettingsView(
        searchTimeScale: .constant(1),
        dotColor: .constant(.white),
        isTimeControlEnabled: true
    )
    .padding()
}
