import SwiftUI
import PhotosUI

struct InputFlowView: View {
    let time: EnergyTime
    @Environment(EnergyStore.self) private var store
    @Environment(Router.self) private var router
    @Environment(AdviceStore.self) private var adviceStore
    
    @State private var step = 1
    @State private var scale = 5
    @State private var selectedCategory: String = ""
    @State private var selectedImage: UIImage?
    @State private var photosPickerItem: PhotosPickerItem?
    @State private var advice: String = ""
    @State private var showAddCategoryPopup = false
    @State private var newCategoryName = ""
    @State private var addingToPositive = false
    
    var body: some View {
        ZStack {
            DesignSystem.Colors.background
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                header
                    .padding(.horizontal)
                    .padding(.top, 10)
                
                ScrollView {
                    VStack(spacing: 0) {
                        VStack(spacing: 0) {
                            content
                            
                            navigationButtons
                                .padding(.vertical, 24)
                                .padding(.horizontal, 32)
                        }
                        .background(time == .morning ? DesignSystem.Colors.Morning.card : DesignSystem.Colors.Evening.card)
                        .cornerRadius(12)
                        .padding(.horizontal, 16)
                        .padding(.top, 20)
                        
                        Spacer(minLength: 100)
                    }
                }
                .scrollDismissesKeyboard(.immediately)
            }
        }
        .navigationBarBackButtonHidden()
        .alert("New Category", isPresented: $showAddCategoryPopup) {
            TextField("Category name", text: $newCategoryName)
            Button("Cancel", role: .cancel) { newCategoryName = "" }
            Button("Add") {
                if !newCategoryName.isEmpty {
                    store.addCustomCategory(newCategoryName, isPositive: addingToPositive)
                    selectedCategory = newCategoryName
                    newCategoryName = ""
                }
            }
        } message: {
            Text("Enter the name for the new category.")
        }
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        .onChange(of: photosPickerItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    selectedImage = image
                }
            }
        }
    }
    
    private var header: some View {
        HStack {
            Button {
                if step > 1 {
                    step -= 1
                } else {
                    router.closeFlow()
                }
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 7)
                        .fill(DesignSystem.Colors.yellow)
                        .frame(width: 30, height: 30)
                    Image(systemName: "chevron.left")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 16, height: 16)
                        .foregroundColor(.black)
                }
            }
            
            Spacer()
            
            Text(time == .morning ? "Morning" : "Evening")
                .font(DesignSystem.Fonts.bold(size: 20))
                .foregroundColor(.white)
            
            Spacer()
            
            Color.clear.frame(width: 30, height: 30)
        }
    }
    
    @ViewBuilder
    private var content: some View {
        VStack(spacing: 20) {
            Text("Step № \(step)")
                .font(DesignSystem.Fonts.bold(size: 20))
                .foregroundColor(DesignSystem.Colors.yellow)
                .padding(.top, 30)
            
            switch step {
            case 1:
                energyStep
            case 2:
                categoryStep
            case 3:
                photoStep
            case 4:
                adviceStep
            default:
                EmptyView()
            }
        }
    }
    
    private var energyStep: some View {
        VStack(spacing: 40) {
            Text("Select your energy on the scale?")
                .font(DesignSystem.Fonts.bold(size: 20))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .frame(width: 230)
            
            VStack(spacing: 15) {
                EnergyScaleInteractiveView(scale: $scale)
                    .padding(.horizontal, 10)
                
                HStack {
                    ForEach(1...10, id: \.self) { i in
                        Text("\(i)")
                            .font(DesignSystem.Fonts.regular(size: 11))
                            .foregroundColor(.white)
                        if i < 10 { Spacer() }
                    }
                }
                .padding(.horizontal, 10)
            }
        }
        .padding(.top, 20)
    }
    
    private var categoryStep: some View {
        VStack(spacing: 20) {
            Text("Select your condition category")
                .font(DesignSystem.Fonts.bold(size: 20))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            VStack(alignment: .leading, spacing: 24) {
                categorySection(title: "Negative categories", categories: Category.morningNegative, custom: store.customNegativeCategories, isPositive: false, color: DesignSystem.Colors.Morning.negative)
                categorySection(title: "Positive categories", categories: Category.morningPositive, custom: store.customPositiveCategories, isPositive: true, color: DesignSystem.Colors.Morning.positive)
            }
            .padding(.bottom, 20)
        }
        .padding(.horizontal, 16)
    }
    
    private func categorySection(title: String, categories: [Category], custom: [String], isPositive: Bool, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(DesignSystem.Fonts.bold(size: 16))
                .foregroundColor(.white)
            
            let allItems = categories.map { $0.name } + custom
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(allItems, id: \.self) { name in
                    Button {
                        selectedCategory = name
                    } label: {
                        Text(name)
                            .font(DesignSystem.Fonts.medium(size: 8))
                            .padding(.vertical, 8)
                            .frame(maxWidth: .infinity, minHeight: 30)
                            .background(color)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(DesignSystem.Colors.yellow, lineWidth: selectedCategory == name ? 1 : 0)
                            )
                    }
                }
                
                // Add new item button
                Button {
                    addingToPositive = isPositive
                    showAddCategoryPopup = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                            .font(DesignSystem.Fonts.bold(size: 8))
                        Text("Add new item")
                            .font(DesignSystem.Fonts.medium(size: 8))
                    }
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, minHeight: 30)
                    .background(DesignSystem.Colors.darkBlue)
                    .foregroundColor(DesignSystem.Colors.gray)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(DesignSystem.Colors.gray, lineWidth: 1)
                    )
                }
            }
        }
    }
    
    private var photoStep: some View {
        VStack(spacing: 20) {
            Text("Add a photo of your condition")
                .font(DesignSystem.Fonts.bold(size: 20))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            PhotosPicker(selection: $photosPickerItem, matching: .images) {
                if let img = selectedImage {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 300, height: 320)
                        .cornerRadius(20)
                        .clipped()
                } else {
                    ZStack {
                        DesignSystem.Colors.darkBlue
                        Image(systemName: "camera.fill")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 48, height: 48)
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .frame(width: 300, height: 320)
                    .cornerRadius(20)
                }
            }
        }
    }
    
    private var adviceStep: some View {
        VStack(spacing: 20) {
            Text("What advice would you like to leave yourself?")
                .font(DesignSystem.Fonts.bold(size: 20))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .frame(width: 329)
            
            ZStack(alignment: .topLeading) {
                if advice.isEmpty {
                    Text("Type your advice here...")
                        .font(DesignSystem.Fonts.regular(size: 16))
                        .foregroundColor(.white.opacity(0.3))
                        .padding(16)
                        .padding(.top, 8)
                }
                
                TextEditor(text: $advice)
                    .font(DesignSystem.Fonts.medium(size: 16))
                    .padding(12)
                    .frame(height: 140)
                    .scrollContentBackground(.hidden)
                    .background(Color(hex: "00391b"))
                    .foregroundColor(.white)
            }
            .cornerRadius(20)
            
            let mySavedAdvice = adviceStore.allAdvice.filter { $0.isUserAdded }
            let favoritePopularAdvice = adviceStore.allAdvice.filter { !$0.isUserAdded && $0.isFavorite }
            
            if !mySavedAdvice.isEmpty || !favoritePopularAdvice.isEmpty {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Saved Advice")
                        .font(DesignSystem.Fonts.bold(size: 16))
                        .foregroundColor(.white)
                    
                    VStack(spacing: 8) {
                        // Show one from user's own advice
                        if let firstMyAdvice = mySavedAdvice.first {
                            adviceButton(text: firstMyAdvice.text)
                        }
                        
                        // Show one from liked popular advice
                        if let firstFavPopular = favoritePopularAdvice.first {
                            adviceButton(text: firstFavPopular.text)
                        }
                    }
                }
                .padding(.top, 20)
            }
        }
        .padding(.horizontal, 16)
    }
    
    private func adviceButton(text: String) -> some View {
        Button {
            advice = text
        } label: {
            Text(text)
                .font(DesignSystem.Fonts.medium(size: 12))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(Color(hex: "00391b"))
                .cornerRadius(20)
        }
    }
    
    private var navigationButtons: some View {
        VStack(spacing: 12) {
            Button {
                nextStep()
            } label: {
                Text(buttonTitle)
                    .font(DesignSystem.Fonts.bold(size: 16))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(DesignSystem.Colors.yellow)
                    .cornerRadius(12)
            }
        }
    }
    
    private var buttonTitle: String {
        if step == 3 {
            return selectedImage == nil ? "Skip" : "Save"
        }
        if step == 4 {
            return "Save"
        }
        return "Next"
    }
    
    private func nextStep() {
        if step == 3 {
            if time == .evening {
                step = 4
            } else {
                saveAndFinish()
            }
            return
        }
        
        let maxStep = (time == .evening ? 4 : 3)
        if step < maxStep {
            step += 1
        } else {
            saveAndFinish()
        }
    }
    
    private func saveAndFinish() {
        let entry = EnergyEntry(
            date: Date(),
            time: time,
            scale: scale,
            category: selectedCategory.isEmpty ? "No category" : selectedCategory,
            photoData: selectedImage?.jpegData(compressionQuality: 0.8),
            advice: advice.isEmpty ? nil : advice
        )
        store.addOrUpdate(entry)
        
        // Add to AdviceStore if it's an evening advice
        if time == .evening && !advice.isEmpty {
            adviceStore.addAdvice(advice)
        }
        
        router.closeFlow()
        router.popToRoot()
    }
}

struct EnergyScaleInteractiveView: View {
    @Binding var scale: Int
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Gradient bar
                RoundedRectangle(cornerRadius: 42)
                    .fill(LinearGradient(gradient: Gradient(colors: [
                        Color(red: 1, green: 0, blue: 0),
                        Color(red: 1, green: 0.32, blue: 0),
                        Color(red: 1, green: 0.7, blue: 0),
                        Color(red: 0.96, green: 1, blue: 0),
                        Color(red: 0.75, green: 1, blue: 0),
                        Color(red: 0.33, green: 1, blue: 0),
                        Color(red: 0, green: 1, blue: 0.47),
                        Color(red: 0, green: 1, blue: 0.83),
                        Color(red: 0, green: 0.93, blue: 1),
                        Color(red: 0, green: 0.56, blue: 1)
                    ]), startPoint: .leading, endPoint: .trailing))
                    .frame(height: 14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 42)
                            .stroke(Color.white, lineWidth: 2)
                    )
                
                // Thumb
                RoundedRectangle(cornerRadius: 22)
                    .fill(.white)
                    .frame(width: 8, height: 28)
                    .offset(x: CGFloat(scale - 1) * (geo.size.width - 8) / 9)
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let percent = min(max(0, value.location.x / geo.size.width), 1)
                        scale = Int(round(percent * 9)) + 1
                    }
            )
        }
        .frame(height: 28)
    }
}
