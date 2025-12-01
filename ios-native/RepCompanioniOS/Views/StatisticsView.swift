import SwiftUI
import Charts

struct StatisticsView: View {
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground(for: colorScheme).ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Träningsstatistik")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundStyle(Color.textPrimary(for: colorScheme))
                                Text("Övervaka din utveckling över tid")
                                    .font(.subheadline)
                                    .foregroundStyle(Color.textSecondary(for: colorScheme))
                            }
                            Spacer()
                        }
                        .padding(.horizontal)
                        
                        // Key Stats Grid
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            StatCard(icon: "calendar", title: "Totala Sessioner", value: "50", subtitle: "Genomförda träningspass", colorScheme: colorScheme)
                            StatCard(icon: "flame", title: "Total Volym", value: "95.8k kg", subtitle: "Lyftat i totalt", colorScheme: colorScheme)
                            StatCard(icon: "dumbbell.fill", title: "Unika Övningar", value: "24", subtitle: "Olika träningsövningar", colorScheme: colorScheme)
                            StatCard(icon: "clock", title: "Snitt Pass", value: "48m", subtitle: "Per träningspass", colorScheme: colorScheme)
                        }
                        .padding(.horizontal)
                        
                        // Weekly Sessions Chart
                        ChartCard(title: "Veckovisa Sessioner", subtitle: "Dina träningspass per vecka över tid", colorScheme: colorScheme) {
                            WeeklySessionsChart()
                        }
                        
                        // Top Exercises Chart
                        ChartCard(title: "Toppövningar", subtitle: "Din mest tränade övning", colorScheme: colorScheme) {
                            TopExercisesChart()
                        }
                        
                        // Exercise Distribution Chart
                        ChartCard(title: "Övningsfördelning", subtitle: "Fördelning av toppövningar", colorScheme: colorScheme) {
                            ExerciseDistributionChart()
                        }
                        
                        // Strength Development Charts
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("Styrkeutveckling")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundStyle(Color.textPrimary(for: colorScheme))
                                Spacer()
                                NavigationLink(destination: ExerciseStatsListView()) {
                                    Text("Visa alla")
                                        .font(.caption)
                                        .foregroundStyle(Color.accentBlue)
                                }
                            }
                            .padding(.horizontal)
                            
                            StrengthChartCard(title: "Squat", current: "70 kg max", average: "38.0 kg snitt", colorScheme: colorScheme)
                            StrengthChartCard(title: "Bänkpress", current: "70 kg max", average: "60.0 kg snitt", colorScheme: colorScheme)
                        }
                        
                        // Health Trends
                        NavigationLink(destination: HealthTrendsView()) {
                            HStack {
                                Image(systemName: "heart.text.square.fill")
                                    .foregroundColor(.red)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Hälsotrender")
                                        .font(.headline)
                                        .foregroundStyle(Color.textPrimary(for: colorScheme))
                                    Text("Se dina hälsomätvärden över tid")
                                        .font(.caption)
                                        .foregroundStyle(Color.textSecondary(for: colorScheme))
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(Color.textSecondary(for: colorScheme))
                            }
                            .padding()
                            .background(Color.cardBackground(for: colorScheme))
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        
                        // History Section
                        VStack(alignment: .leading) {
                            Text("Träningshistorik")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundStyle(Color.textPrimary(for: colorScheme))
                                .padding(.horizontal)
                            
                            ForEach(0..<5, id: \.self) { i in
                                HistoryRow(title: "Pass A", date: "25 nov. 2025", time: "00:19", status: "Avbrutet", colorScheme: colorScheme)
                            }
                        }
                        .padding(.bottom, 20)
                    }
                    .padding(.top)
                }
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Components

struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let subtitle: String
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(Color.textSecondary(for: colorScheme))
                Text(title)
                    .font(.caption)
                    .foregroundStyle(Color.textSecondary(for: colorScheme))
            }
            
            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundStyle(Color.textPrimary(for: colorScheme))
            
            Text(subtitle)
                .font(.caption2)
                .foregroundStyle(Color.textSecondary(for: colorScheme))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardBackground(for: colorScheme))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}

struct ChartCard<Content: View>: View {
    let title: String
    let subtitle: String
    let colorScheme: ColorScheme
    let content: Content
    
    init(title: String, subtitle: String, colorScheme: ColorScheme, @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.colorScheme = colorScheme
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary(for: colorScheme))
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(Color.textSecondary(for: colorScheme))
            }
            
            content
                .frame(height: 200)
        }
        .padding()
        .background(Color.cardBackground(for: colorScheme))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

struct WeeklySessionsChart: View {
    let data = [
        (week: "18 sep", count: 0),
        (week: "25 sep", count: 40),
        (week: "2 okt", count: 12),
        (week: "9 okt", count: 0),
        (week: "16 okt", count: 0),
        (week: "23 okt", count: 40),
        (week: "30 okt", count: 12),
        (week: "6 nov", count: 0),
        (week: "13 nov", count: 0),
        (week: "20 nov", count: 40),
        (week: "27 nov", count: 12)
    ]
    
    var body: some View {
        Chart {
            ForEach(data, id: \.week) { item in
                LineMark(
                    x: .value("Week", item.week),
                    y: .value("Sessions", item.count)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(Color.accentBlue)
                
                PointMark(
                    x: .value("Week", item.week),
                    y: .value("Sessions", item.count)
                )
                .foregroundStyle(Color.accentBlue)
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading)
        }
    }
}

struct TopExercisesChart: View {
    let data = [
        (name: "Knäböj", value: 12000),
        (name: "Bänk", value: 11000),
        (name: "Rodd", value: 9500),
        (name: "Swing", value: 9000),
        (name: "Walk", value: 7000)
    ]
    
    var body: some View {
        Chart {
            ForEach(data, id: \.name) { item in
                BarMark(
                    x: .value("Name", item.name),
                    y: .value("Volume", item.value)
                )
                .foregroundStyle(Color(hex: "00C896")) // Greenish
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading)
        }
    }
}

struct ExerciseDistributionChart: View {
    let data = [
        (name: "Ben", value: 50, color: Color(hex: "00C896")),
        (name: "Bröst", value: 35, color: Color.blue),
        (name: "Rygg", value: 39, color: Color.red),
        (name: "Axlar", value: 33, color: Color.orange),
        (name: "Armar", value: 9, color: Color.purple)
    ]
    
    var body: some View {
        Chart {
            ForEach(data, id: \.name) { item in
                SectorMark(
                    angle: .value("Value", item.value),
                    innerRadius: .ratio(0),
                    outerRadius: .ratio(1.0)
                )
                .foregroundStyle(item.color)
            }
        }
    }
}

struct StrengthChartCard: View {
    let title: String
    let current: String
    let average: String
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary(for: colorScheme))
                Spacer()
                VStack(alignment: .trailing) {
                    Text(current)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(Color.textSecondary(for: colorScheme))
                    Text(average)
                        .font(.caption2)
                        .foregroundStyle(Color.textSecondary(for: colorScheme))
                }
            }
            
            Chart {
                ForEach(0..<10, id: \.self) { i in
                    LineMark(
                        x: .value("Date", i),
                        y: .value("Weight", [25, 25, 30, 30, 10, 10, 10, 10, 20, 20][i])
                    )
                    .interpolationMethod(.stepCenter)
                    .foregroundStyle(Color.accentBlue)
                    
                    PointMark(
                        x: .value("Date", i),
                        y: .value("Weight", [25, 25, 30, 30, 10, 10, 10, 10, 20, 20][i])
                    )
                    .foregroundStyle(Color.accentBlue)
                }
            }
            .frame(height: 150)
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .chartXAxis(.hidden)
        }
        .padding()
        .background(Color.cardBackground(for: colorScheme))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

struct HistoryRow: View {
    let title: String
    let date: String
    let time: String
    let status: String
    let colorScheme: ColorScheme
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary(for: colorScheme))
                HStack(spacing: 12) {
                    Label(date, systemImage: "calendar")
                    Label(time, systemImage: "clock")
                }
                .font(.caption)
                .foregroundStyle(Color.textSecondary(for: colorScheme))
            }
            
            Spacer()
            
            Text(status)
                .font(.caption)
                .fontWeight(.bold)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.red.opacity(0.8))
                .foregroundColor(.white)
                .cornerRadius(4)
        }
        .padding()
        .background(Color.cardBackground(for: colorScheme))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}
