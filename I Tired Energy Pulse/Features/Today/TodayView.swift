import SwiftUI

struct TodayView: View {
    @Environment(EnergyStore.self) private var store
    @Environment(Router.self) private var router
    
    var body: some View {
        ZStack {
            DesignSystem.Colors.background.ignoresSafeArea()
            
            if let time = router.currentFlow {
                InputFlowView(time: time)
                    .environment(router)
                    .environment(store)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        header
                        
                        EnergyCard(time: .morning, entry: store.entry(for: Date(), time: .morning)) {
                            router.startFlow(.morning)
                        }
                        
                        EnergyCard(time: .evening, entry: store.entry(for: Date(), time: .evening)) {
                            router.startFlow(.evening)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 100)
                }
            }
        }
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Today")
                .font(DesignSystem.Fonts.bold(size: 32))
                .foregroundColor(.white)
            Text("Listen to your energy.")
                .font(DesignSystem.Fonts.medium(size: 16))
                .foregroundColor(.white)
        }
        .padding(.top, 20)
    }
}

struct EnergyCard: View {
    let time: EnergyTime
    let entry: EnergyEntry?
    let action: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            header
            
            if let entry = entry {
                filledContent(entry)
            } else {
                emptyContent
            }
        }
        .background(time == .morning ? DesignSystem.Colors.Morning.card : DesignSystem.Colors.Evening.card)
        .cornerRadius(4)
    }
    
    private var header: some View {
        HStack {
            Image(systemName: time == .morning ? "sun.max.fill" : "moon.fill")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 20, height: 20)
                .foregroundColor(.white)
            
            Text(time == .morning ? "Morning" : "Evening")
                .font(DesignSystem.Fonts.bold(size: 16))
                .foregroundColor(.white)
            
            Spacer()
            
            if entry != nil {
                Button(action: action) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 7)
                            .fill(DesignSystem.Colors.yellow)
                            .frame(width: 30, height: 30)
                        Image(systemName: "pencil")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 16, height: 16)
                            .foregroundColor(.black)
                    }
                }
            }
        }
        .padding()
        .background(time == .morning ? DesignSystem.Colors.Morning.header : DesignSystem.Colors.Evening.header)
    }
    
    private var emptyContent: some View {
        HStack {
            Text("How do you feel?")
                .font(DesignSystem.Fonts.bold(size: 18))
                .foregroundColor(.white)
            Spacer()
            Button(action: action) {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .bold))
                    .padding(8)
                    .background(DesignSystem.Colors.yellow)
                    .foregroundColor(.black)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding()
        .frame(height: 100)
    }
    
    private func filledContent(_ entry: EnergyEntry) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Your feelings")
                        .font(DesignSystem.Fonts.bold(size: 16))
                    Text("Category: \(entry.category)")
                        .font(DesignSystem.Fonts.regular(size: 14))
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Fatigue scale:")
                        .font(DesignSystem.Fonts.regular(size: 14))
                    
                    EnergyScaleView(scale: entry.scale)
                }
            }
            .foregroundColor(.white)
            
            Spacer()
            
            if let data = entry.photoData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 120, height: 100)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            } else {
                ZStack {
                    Color.white.opacity(0.05)
                    Image(systemName: "camera.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white.opacity(0.2))
                }
                .frame(width: 120, height: 100)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
        .padding()
    }
}

struct EnergyScaleView: View {
    let scale: Int
    
    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(LinearGradient(gradient: Gradient(colors: [.red, .orange, .yellow, .green, .blue]), startPoint: .leading, endPoint: .trailing))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.white)
                        .frame(width: 4, height: 16)
                        .offset(x: CGFloat(scale - 1) * (geo.size.width - 4) / 9)
                }
            }
            .frame(height: 16)
            
            HStack {
                ForEach(1...10, id: \.self) { i in
                    Text("\(i)")
                        .font(DesignSystem.Fonts.regular(size: 6))
                        .foregroundColor(.white)
                    if i < 10 { Spacer() }
                }
            }
        }
    }
}
