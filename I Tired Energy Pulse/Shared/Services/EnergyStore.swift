import Foundation
import Observation

@Observable
final class EnergyStore {
    private(set) var entries: [EnergyEntry] = []
    var customNegativeCategories: [String] = []
    var customPositiveCategories: [String] = []
    
    init() {
        load()
        loadCategories()
    }
    
    func addOrUpdate(_ entry: EnergyEntry) {
        if let index = entries.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: entry.date) && $0.time == entry.time }) {
            entries[index] = entry
        } else {
            entries.append(entry)
        }
        save()
    }
    
    func addCustomCategory(_ name: String, isPositive: Bool) {
        if isPositive {
            if !customPositiveCategories.contains(name) {
                customPositiveCategories.append(name)
            }
        } else {
            if !customNegativeCategories.contains(name) {
                customNegativeCategories.append(name)
            }
        }
        saveCategories()
    }
    
    private func saveCategories() {
        UserDefaults.standard.set(customNegativeCategories, forKey: "custom_neg_cats")
        UserDefaults.standard.set(customPositiveCategories, forKey: "custom_pos_cats")
    }
    
    private func loadCategories() {
        customNegativeCategories = UserDefaults.standard.stringArray(forKey: "custom_neg_cats") ?? []
        customPositiveCategories = UserDefaults.standard.stringArray(forKey: "custom_pos_cats") ?? []
    }
    
    func entry(for date: Date, time: EnergyTime) -> EnergyEntry? {
        entries.first { Calendar.current.isDate($0.date, inSameDayAs: date) && $0.time == time }
    }
    
    private func save() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: "energy_entries")
        }
    }
    
    private func load() {
        if let data = UserDefaults.standard.data(forKey: "energy_entries"),
           let decoded = try? JSONDecoder().decode([EnergyEntry].self, from: data) {
            entries = decoded
        }
    }
}

