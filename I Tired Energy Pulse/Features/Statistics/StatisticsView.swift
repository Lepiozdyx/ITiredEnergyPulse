import SwiftUI
import Charts

struct StatisticsView: View {
    @Environment(EnergyStore.self) private var store
    @State private var period: Period = .week
    @State private var selectedTime: EnergyTime = .morning
    
    enum Period: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case year = "Year"
    }
    
    private var filteredEntries: [EnergyEntry] {
        let calendar = Calendar.current
        let now = Date()
        
        switch period {
        case .week:
            guard let startDate = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now)) else { return [] }
            return store.entries.filter { $0.date >= startDate }
        case .month:
            guard let range = calendar.dateInterval(of: .month, for: now) else { return [] }
            return store.entries.filter { $0.date >= range.start && $0.date < range.end }
        case .year:
            guard let range = calendar.dateInterval(of: .year, for: now) else { return [] }
            return store.entries.filter { $0.date >= range.start && $0.date < range.end }
        }
    }
    
    var body: some View {
        ZStack {
            DesignSystem.Colors.background.ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    periodSelector
                    timeSelector
                }
                .padding(.horizontal)
                .padding(.bottom, 8)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        energyChartSection
                        sentimentChartsSection
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 100)
                }
            }
        }
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Statistics")
                .font(DesignSystem.Fonts.bold(size: 32))
                .foregroundColor(.white)
            Text("Dynamics of morning and evening state")
                .font(DesignSystem.Fonts.medium(size: 16))
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(.top, 20)
    }
    
    private var periodSelector: some View {
        HStack(spacing: 0) {
            ForEach(Period.allCases, id: \.self) { p in
                Button {
                    withAnimation {
                        period = p
                    }
                } label: {
                    Text(p.rawValue)
                        .font(DesignSystem.Fonts.bold(size: 14))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(period == p ? DesignSystem.Colors.yellow : Color.clear)
                        .foregroundColor(period == p ? .black : .white)
                        .cornerRadius(12)
                }
            }
        }
        .background(DesignSystem.Colors.tabBackground)
        .cornerRadius(12)
    }
    
    private var timeSelector: some View {
        HStack {
            Text("Time period:")
                .font(DesignSystem.Fonts.bold(size: 20))
                .foregroundColor(.white)
            Menu {
                Button("Morning") { selectedTime = .morning }
                Button("Evening") { selectedTime = .evening }
            } label: {
                HStack(spacing: 4) {
                    Text(selectedTime == .morning ? "morning" : "evening")
                        .font(DesignSystem.Fonts.bold(size: 20))
                        .foregroundColor(DesignSystem.Colors.yellow)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(DesignSystem.Colors.yellow)
                }
            }
        }
    }
    
    private var energyChartSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image("LightningIcon")
                    .resizable()
                    .frame(width: 14, height: 14)
                Text(selectedTime == .morning ? "Morning energy" : "Evening energy")
                    .foregroundColor(.white)
                    .font(DesignSystem.Fonts.bold(size: 16))
            }
            
            Chart {
                ForEach(filteredEntries.filter { $0.time == selectedTime }.sorted(by: { $0.date < $1.date })) { entry in
                    LineMark(
                        x: .value("Day", entry.date),
                        y: .value("Energy", entry.scale)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(selectedTime == .morning ? DesignSystem.Colors.Morning.card : DesignSystem.Colors.Evening.card)
                    
                    PointMark(
                        x: .value("Day", entry.date),
                        y: .value("Energy", entry.scale)
                    )
                    .foregroundStyle(selectedTime == .morning ? DesignSystem.Colors.Morning.card : DesignSystem.Colors.Evening.card)
                    
                    AreaMark(
                        x: .value("Day", entry.date),
                        y: .value("Energy", entry.scale)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                (selectedTime == .morning ? DesignSystem.Colors.Morning.card : DesignSystem.Colors.Evening.card).opacity(0.5),
                                .clear
                            ]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
            }
            .frame(height: 200)
            .chartYScale(domain: 1...10)
            .chartXScale(domain: chartXDomain())
            .chartYAxis {
                AxisMarks(position: .leading, values: Array(1...10)) { value in
                    AxisValueLabel()
                        .foregroundStyle(.white.opacity(0.5))
                        .font(.system(size: 10))
                }
            }
            .chartXAxis {
                switch period {
                case .week:
                    AxisMarks(values: .stride(by: .day)) { value in
                        AxisValueLabel(format: .dateTime.day())
                            .foregroundStyle(.white.opacity(0.5))
                            .font(.system(size: 10))
                    }
                case .month:
                    AxisMarks(values: calculateMonthAxisValues()) { value in
                        AxisValueLabel(format: .dateTime.day())
                            .foregroundStyle(.white.opacity(0.5))
                            .font(.system(size: 10))
                    }
                case .year:
                    AxisMarks(values: .stride(by: .month)) { value in
                        AxisValueLabel(format: .dateTime.month(.narrow))
                            .foregroundStyle(.white.opacity(0.5))
                            .font(.system(size: 10))
                    }
                }
            }
        }
        .padding()
        .background(DesignSystem.Colors.cardBackground)
        .cornerRadius(24)
    }
    
    private func chartXDomain() -> ClosedRange<Date> {
        let calendar = Calendar.current
        let now = Date()
        
        switch period {
        case .week:
            let start = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now))!
            let end = calendar.date(bySettingHour: 23, minute: 59, second: 59, of: now)!
            return start...end
        case .month:
            let range = calendar.dateInterval(of: .month, for: now)!
            return range.start...calendar.date(byAdding: .second, value: -1, to: range.end)!
        case .year:
            let range = calendar.dateInterval(of: .year, for: now)!
            return range.start...calendar.date(byAdding: .second, value: -1, to: range.end)!
        }
    }
    
    private func calculateMonthAxisValues() -> [Date] {
        let calendar = Calendar.current
        let now = Date()
        guard let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now)),
              let range = calendar.range(of: .day, in: .month, for: now) else {
            return []
        }
        
        let day1 = startOfMonth
        let day15 = calendar.date(byAdding: .day, value: 14, to: startOfMonth)!
        let lastDay = calendar.date(byAdding: .day, value: range.count - 1, to: startOfMonth)!
        
        return [day1, day15, lastDay]
    }
    
    private var sentimentChartsSection: some View {
        VStack(spacing: 20) {
            sentimentSection(title: "Positive", isPositive: true)
            sentimentSection(title: "Negative", isPositive: false)
        }
    }
    
    private func sentimentSection(title: String, isPositive: Bool) -> some View {
        let entries = filteredEntries.filter { isPositive ? $0.scale >= 6 : $0.scale <= 5 }
        let counts = Dictionary(grouping: entries, by: { $0.category }).mapValues { $0.count }
        let total = counts.values.reduce(0, +)
        let sortedCounts = counts.sorted(by: { $0.value > $1.value })
        
        let colors: [Color] = isPositive ? [
            Color(hex: "0E8A39"), Color(hex: "BCFDCD"), Color(hex: "55CC7D"), 
            Color(hex: "6FEB97"), Color(hex: "00AE3E"), Color(hex: "4FD27C"),
            Color(hex: "26663E"), Color(hex: "1D8342")
        ] : [
            Color(hex: "FF0000"), Color(hex: "FF6952"), Color(hex: "A40000"),
            Color(hex: "F00000"), Color(hex: "FF4646"), Color(hex: "E63434"),
            Color(hex: "AE0000"), Color(hex: "E50000")
        ]
        
        return VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image("LightningIcon")
                    .resizable()
                    .frame(width: 14, height: 14)
                Text(title)
                    .foregroundColor(.white)
                    .font(DesignSystem.Fonts.bold(size: 16))
            }
            
            HStack(alignment: .center, spacing: 20) {
                // Donut Chart
                ZStack {
                    if total > 0 {
                        Chart {
                            ForEach(Array(sortedCounts.enumerated()), id: \.offset) { index, element in
                                SectorMark(
                                    angle: .value("Count", element.value),
                                    angularInset: 1.5
                                )
                                .foregroundStyle(colors[index % colors.count])
                                .annotation(position: .overlay) {
                                    Text("\(Int(round(Double(element.value) / Double(total) * 100)))%")
                                        .font(DesignSystem.Fonts.bold(size: 10))
                                        .foregroundColor(.black)
                                }
                            }
                        }
                        .frame(width: 140, height: 140)
                        .chartLegend(.hidden)
                    } else {
                        Circle()
                            .fill(Color.white.opacity(0.1))
                            .frame(width: 140, height: 140)
                    }
                }
                
                // Legend
                VStack(alignment: .leading, spacing: 8) {
                    if total > 0 {
                        ForEach(Array(sortedCounts.prefix(8).enumerated()), id: \.offset) { index, element in
                            HStack(spacing: 4) {
                                Text(element.key)
                                    .font(DesignSystem.Fonts.medium(size: 12))
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                                
                                Text("—")
                                    .foregroundColor(.white.opacity(0.7))
                                
                                Text("\(Int(round(Double(element.value) / Double(total) * 100)))%")
                                    .font(DesignSystem.Fonts.bold(size: 12))
                                    .foregroundColor(colors[index % colors.count])
                            }
                        }
                    } else {
                        Text("No data yet")
                            .font(DesignSystem.Fonts.regular(size: 14))
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .background(DesignSystem.Colors.cardBackground)
        .cornerRadius(24)
    }
}
