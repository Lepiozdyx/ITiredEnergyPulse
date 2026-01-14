import SwiftUI

private enum Constants {
    static let tabSelectorWidth: CGFloat = 361
    static let tabSelectorHeight: CGFloat = 44
    static let cardMaxWidth: CGFloat = 361
    static let archiveItemWidth: CGFloat = 361
    static let archiveItemHeight: CGFloat = 67
    static let miniImageSize: CGFloat = 51
}

struct AdviceListView: View {
    @Environment(AdviceStore.self) private var adviceStore
    @State private var selectedTab = 0
    @State private var currentAdviceIndex = 0
    @State private var showAddAdvice = false
    @State private var showArchive = false
    
    private var popularAdvice: [Advice] {
        adviceStore.allAdvice.filter { !$0.isUserAdded && !$0.isArchived }
    }
    
    private var userAdvice: [Advice] {
        adviceStore.allAdvice.filter { $0.isUserAdded }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            header
            tabSelector
            
            if selectedTab == 0 {
                popularAdviceView
            } else {
                myAdviceList
            }
        }
        .background(DesignSystem.Colors.background)
        .sheet(isPresented: $showAddAdvice) {
            AddAdviceView()
                .environment(adviceStore)
        }
        .fullScreenCover(isPresented: $showArchive) {
            ArchiveView()
                .environment(adviceStore)
        }
    }
    
    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Advice")
                    .font(DesignSystem.Fonts.bold(size: 32))
                Text("Small steps make a real difference.")
                    .font(DesignSystem.Fonts.medium(size: 16))
            }
            .foregroundColor(.white)
            
            Spacer()
            
            IconButton(systemName: "archivebox.fill") {
                showArchive = true
            }
        }
        .padding()
    }
    
    private var tabSelector: some View {
        HStack(spacing: 4) {
            tabButton(title: "Popular advice", index: 0)
            tabButton(title: "My advice", index: 1)
        }
        .padding(4)
        .frame(width: Constants.tabSelectorWidth, height: Constants.tabSelectorHeight)
        .background(DesignSystem.Colors.tabBackground)
        .cornerRadius(12)
        .padding(.horizontal)
    }
    
    private func tabButton(title: String, index: Int) -> some View {
        Button {
            selectedTab = index
        } label: {
            Text(title)
                .font(DesignSystem.Fonts.bold(size: 14))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(selectedTab == index ? DesignSystem.Colors.yellow : Color.clear)
                .foregroundColor(selectedTab == index ? .black : .white)
                .cornerRadius(10)
        }
    }
    
    private var popularAdviceView: some View {
        Group {
            if !popularAdvice.isEmpty {
                AdviceCard(
                    advice: popularAdvice[currentAdviceIndex],
                    onNext: {
                        currentAdviceIndex = (currentAdviceIndex + 1) % popularAdvice.count
                    },
                    onBack: {
                        currentAdviceIndex = (currentAdviceIndex - 1 + popularAdvice.count) % popularAdvice.count
                    }
                )
                .padding(.top, 10)
                .padding(.bottom, 70)
                .padding(.horizontal, 16)
            } else {
                VStack {
                    Text("No advice available")
                        .font(DesignSystem.Fonts.medium(size: 16))
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(maxHeight: .infinity)
    }
    
    private var myAdviceList: some View {
        VStack {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(userAdvice) { item in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Advice")
                                    .font(DesignSystem.Fonts.bold(size: 18))
                                    .foregroundColor(DesignSystem.Colors.yellow)
                                Text(item.text)
                                    .font(DesignSystem.Fonts.medium(size: 14))
                                    .foregroundColor(.white)
                            }
                            Spacer()
                            Button {
                                Task { @MainActor in
                                    try? await Task.sleep(nanoseconds: 100_000_000)
                                    adviceStore.delete(item)
                                }
                            } label: {
                                Text("Delete")
                                    .font(DesignSystem.Fonts.bold(size: 12))
                                    .foregroundColor(.black)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(DesignSystem.Colors.yellow)
                                    .cornerRadius(8)
                            }
                        }
                        .padding()
                        .background(DesignSystem.Colors.Evening.card)
                        .cornerRadius(12)
                    }
                }
                .padding()
            }
            
            Button {
                showAddAdvice = true
            } label: {
                Text("Add Advice")
                    .font(DesignSystem.Fonts.bold(size: 16))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(DesignSystem.Colors.yellow)
                    .cornerRadius(12)
                    .padding()
            }
            .padding(.bottom, 80)
        }
    }
}

struct AdviceCard: View {
    let advice: Advice
    let onNext: () -> Void
    let onBack: () -> Void
    @Environment(AdviceStore.self) private var adviceStore
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .top) {
                if let imageName = advice.imageName {
                    Image(imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                        .clipped()
                        .cornerRadius(16)
                } else {
                    Rectangle()
                        .fill(Color.white.opacity(0.1))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .cornerRadius(16)
                }
                
                HStack {
                    IconButton(systemName: "archivebox.fill") {
                        Task { @MainActor in
                            try? await Task.sleep(nanoseconds: 100_000_000)
                            adviceStore.toggleArchive(advice)
                        }
                    }
                    
                    Spacer()
                    
                    IconButton(
                        systemName: advice.isFavorite ? "heart.fill" : "heart",
                        iconColor: advice.isFavorite ? .red : .black
                    ) {
                        adviceStore.toggleFavorite(advice)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
            }
            .padding(.top, 16)
            .padding(.horizontal, 16)
            .frame(minHeight: 0, maxHeight: .infinity)
            .clipped()
            .layoutPriority(0)
            
            VStack(spacing: 8) {
                Text("Advice")
                    .font(DesignSystem.Fonts.bold(size: 20))
                    .foregroundColor(DesignSystem.Colors.yellow)
                
                Text(advice.text)
                    .font(DesignSystem.Fonts.medium(size: 14))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 12)
            .padding(.horizontal, 32)
            .layoutPriority(1)
            
            VStack(spacing: 12) {
                Button(action: onNext) {
                    Text("Next")
                        .font(DesignSystem.Fonts.bold(size: 16))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 55)
                        .background(DesignSystem.Colors.yellow)
                        .cornerRadius(12)
                }
                
                Button(action: onBack) {
                    Text("Back")
                        .font(DesignSystem.Fonts.bold(size: 16))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 55)
                        .background(DesignSystem.Colors.Evening.header)
                        .cornerRadius(12)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 20)
            .padding(.bottom, 16)
            .layoutPriority(1)
        }
        .frame(maxWidth: Constants.cardMaxWidth)
        .frame(maxHeight: .infinity)
        .background(DesignSystem.Colors.Evening.card)
        .cornerRadius(32)
    }
}

struct AddAdviceView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AdviceStore.self) private var adviceStore
    @State private var text = ""
    @FocusState private var isTextEditorFocused: Bool
    
    var body: some View {
        ZStack {
            DesignSystem.Colors.background.ignoresSafeArea()
            
            VStack(spacing: 20) {
                HStack {
                    IconButton(systemName: "chevron.left") {
                        dismiss()
                    }
                    
                    Text("Add Advice")
                        .font(DesignSystem.Fonts.bold(size: 20))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                }
                
                ZStack(alignment: .topLeading) {
                    if text.isEmpty {
                        Text("Type your advice here...")
                            .font(DesignSystem.Fonts.regular(size: 16))
                            .foregroundColor(.gray)
                            .padding(16)
                            .padding(.top, 8)
                    }
                    
                    TextEditor(text: $text)
                        .font(DesignSystem.Fonts.medium(size: 16))
                        .padding(12)
                        .frame(height: 200)
                        .scrollContentBackground(.hidden)
                        .background(Color.white.opacity(0.05))
                        .foregroundColor(.white)
                        .focused($isTextEditorFocused)
                        .toolbar {
                            ToolbarItemGroup(placement: .keyboard) {
                                Spacer()
                                Button("Done") {
                                    isTextEditorFocused = false
                                }
                            }
                        }
                }
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(DesignSystem.Colors.Evening.card, lineWidth: 2)
                )
                .padding(.top, 40)
                
                Spacer()
                
                Button {
                    adviceStore.addAdvice(text)
                    dismiss()
                } label: {
                    Text("Save")
                        .font(DesignSystem.Fonts.bold(size: 16))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(DesignSystem.Colors.yellow)
                        .cornerRadius(12)
                }
            }
            .padding()
        }
    }
}

struct ArchiveView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AdviceStore.self) private var adviceStore
    
    var body: some View {
        ZStack {
            DesignSystem.Colors.background.ignoresSafeArea()
            
            VStack(spacing: 0) {
                header
                
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(adviceStore.allAdvice.filter { $0.isArchived }) { item in
                            archiveItem(item: item)
                        }
                    }
                    .padding(.top, 20)
                }
            }
        }
    }
    
    private var header: some View {
        HStack {
            IconButton(assetName: "IconBack") {
                dismiss()
            }
            
            Text("Archive")
                .font(DesignSystem.Fonts.bold(size: 20))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal)
        .padding(.top, 20)
    }
    
    private func archiveItem(item: Advice) -> some View {
        HStack(spacing: 12) {
            if let imageName = item.imageName {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: Constants.miniImageSize, height: Constants.miniImageSize)
                    .cornerRadius(10)
                    .clipped()
            } else {
                Rectangle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: Constants.miniImageSize, height: Constants.miniImageSize)
                    .cornerRadius(10)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Advice")
                    .font(DesignSystem.Fonts.bold(size: 14))
                    .foregroundColor(.white)
                Text(item.text)
                    .font(DesignSystem.Fonts.medium(size: 8))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .frame(width: 130, alignment: .leading)
            }
            
            Spacer()
            
            Button {
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 100_000_000)
                    adviceStore.toggleArchive(item)
                }
            } label: {
                VStack(spacing: 0) {
                    Text("Return to")
                    Text("advice")
                }
                .font(DesignSystem.Fonts.bold(size: 8))
                .foregroundColor(.black)
                .frame(width: 63, height: 35)
                .background(DesignSystem.Colors.yellow)
                .cornerRadius(12)
            }
        }
        .padding(.horizontal, 8)
        .frame(width: Constants.archiveItemWidth, height: Constants.archiveItemHeight)
        .background(DesignSystem.Colors.Morning.card)
        .cornerRadius(20)
    }
}

private struct IconButton: View {
    let systemName: String?
    let assetName: String?
    let iconColor: Color
    let action: () -> Void
    
    init(
        systemName: String,
        iconColor: Color = .black,
        action: @escaping () -> Void
    ) {
        self.systemName = systemName
        self.assetName = nil
        self.iconColor = iconColor
        self.action = action
    }
    
    init(
        assetName: String,
        action: @escaping () -> Void
    ) {
        self.systemName = nil
        self.assetName = assetName
        self.iconColor = .black
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 7)
                    .fill(DesignSystem.Colors.yellow)
                    .frame(width: 30, height: 30)
                
                if let systemName {
                    Image(systemName: systemName)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 16, height: 16)
                        .foregroundColor(iconColor)
                } else if let assetName {
                    Image(assetName)
                        .resizable()
                        .frame(width: 30, height: 30)
                }
            }
        }
    }
}
