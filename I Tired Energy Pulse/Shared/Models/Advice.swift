import Foundation

struct Advice: Identifiable, Codable, Hashable {
    var id = UUID()
    let text: String
    var isUserAdded: Bool
    var isArchived: Bool = false
    var isFavorite: Bool = false
    var imageName: String?
}

@Observable
final class AdviceStore {
    private(set) var allAdvice: [Advice] = []
    
    init() {
        load()
        // Force reset to English if Russian is detected or if old advice text is present
        if allAdvice.isEmpty || 
           allAdvice.contains(where: { $0.text.contains("Выключи") }) || 
           allAdvice.contains(where: { $0.text.contains("Stay hydrated") }) ||
           allAdvice.filter({ !$0.isUserAdded }).count < 20 {
            setupDefaultAdvice()
        }
    }
    
    func addAdvice(_ text: String) {
        let newAdvice = Advice(text: text, isUserAdded: true)
        allAdvice.append(newAdvice)
        save()
    }
    
    func toggleArchive(_ advice: Advice) {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 100_000_000)
            if let index = allAdvice.firstIndex(where: { $0.id == advice.id }) {
                allAdvice[index].isArchived.toggle()
                save()
            }
        }
    }
    
    func toggleFavorite(_ advice: Advice) {
        if let index = allAdvice.firstIndex(where: { $0.id == advice.id }) {
            allAdvice[index].isFavorite.toggle()
            save()
        }
    }
    
    func delete(_ advice: Advice) {
        allAdvice.removeAll { $0.id == advice.id }
        save()
    }
    
    private func save() {
        if let data = try? JSONEncoder().encode(allAdvice) {
            UserDefaults.standard.set(data, forKey: "all_advice")
        }
    }
    
    private func load() {
        if let data = UserDefaults.standard.data(forKey: "all_advice"),
           let decoded = try? JSONDecoder().decode([Advice].self, from: data) {
            allAdvice = decoded
        }
    }
    
    private func setupDefaultAdvice() {
        let defaults = [
            "Turn off all screens 1 hour before bed.",
            "Do 5 minutes of 4-7-8 breathing (inhale 4 sec, hold 7, exhale 8).",
            "Drink a glass of water with lemon—dehydration mimics fatigue.",
            "Take a 10-minute walk outside—no headphones, just observing.",
            "Eat a handful of almonds or walnuts—healthy fats stabilize energy.",
            "Open a window for 2 minutes—even in winter. Fresh air resets your brain.",
            "Stand up and stretch every 50 minutes—set a silent phone alert.",
            "Chew your food slowly—digestion drains energy if rushed.",
            "Wear blue-light-blocking glasses after sunset if you must use screens.",
            "Take a cold splash on your wrists—triggers alertness without adrenaline spike.",
            "Write down your top 3 tasks for tomorrow—then close the notebook. Mental offloading = rest.",
            "Eat protein within 30 minutes of waking (e.g., yogurt, eggs)—prevents mid-morning crash.",
            "Keep your bedroom 2–3°C cooler than the rest of the house—optimizes sleep depth.",
            "Switch your phone to grayscale mode after 7 PM—reduces dopamine-driven scrolling.",
            "Do a 2-minute “power tidy”—clear one surface (desk, kitchen counter). Visual calm = mental calm.",
            "Avoid sugary snacks after 3 PM—they cause energy dips by evening.",
            "Put your alarm clock across the room—forces you out of bed, not into snooze limbo.",
            "Take a 20-minute nap before 3 PM—or skip it. Late naps fragment night sleep.",
            "Eat dinner at least 3 hours before bed—digestion disrupts deep sleep cycles."
        ]
        
        let existingUserAdded = allAdvice.filter { $0.isUserAdded }
        let defaultAdvices = defaults.enumerated().map { index, text in
            // Use existing images advice_1 to advice_19
            let imgIndex = (index % 19) + 1
            return Advice(text: text, isUserAdded: false, imageName: "advice_\(imgIndex)")
        }
        
        allAdvice = defaultAdvices + existingUserAdded
        save()
    }
}
