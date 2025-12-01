import SwiftUI

struct ProfileView: View {
    @Environment(\.colorScheme) private var systemColorScheme
    @AppStorage("selectedTheme") private var selectedTheme = "Main"
    @AppStorage("colorScheme") private var colorScheme = "System"
    @StateObject private var authService = AuthService.shared
    
    // Get the effective color scheme (user preference or system)
    private var effectiveColorScheme: ColorScheme {
        switch colorScheme {
        case "Light": return .light
        case "Dark": return .dark
        default: return systemColorScheme
        }
    }
    
    let themes = [
        ("Main", Color(hex: "00BFA5")),
        ("Forest", Color(hex: "2E7D32")),
        ("Purple", Color(hex: "7C4DFF")),
        ("Ocean", Color(hex: "0288D1")),
        ("Sunset", Color(hex: "FF6F00")),
        ("Slate", Color(hex: "607D8B")),
        ("Crimson", Color(hex: "C62828")),
        ("Pink", Color(hex: "E91E63"))
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground(for: effectiveColorScheme).ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Profile Header
                        VStack(spacing: 16) {
                            ZStack(alignment: .bottomTrailing) {
                                Circle()
                                    .fill(Color(hex: "00BFA5"))
                                    .frame(width: 80, height: 80)
                                    .overlay(
                                        Text("👤")
                                            .font(.system(size: 40))
                                    )
                                
                                Circle()
                                    .fill(Color.cardBackground(for: effectiveColorScheme))
                                    .frame(width: 28, height: 28)
                                    .overlay(
                                        Image(systemName: "pencil")
                                            .font(.system(size: 12))
                                            .foregroundColor(.white)
                                    )
                            }
                            
                            VStack(spacing: 4) {
                                Text("Dev")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundStyle(Color.textPrimary(for: effectiveColorScheme))
                                Text("dev@test.com")
                                    .font(.subheadline)
                                    .foregroundStyle(Color.textSecondary(for: effectiveColorScheme))
                            }
                            
                            // Stats Row
                            HStack(spacing: 40) {
                                StatItem(icon: "calendar", label: "Pass/vecka", value: "6", colorScheme: effectiveColorScheme)
                                StatItem(icon: "clock", label: "Min/pass", value: "60", colorScheme: effectiveColorScheme)
                                StatItem(icon: "flame", label: "Ålder", value: "45", colorScheme: effectiveColorScheme)
                            }
                            .padding(.top, 8)
                            
                            // User Info Row
                            HStack(spacing: 40) {
                                InfoItem(label: "Kön", value: "Man", colorScheme: effectiveColorScheme)
                                InfoItem(label: "Träningsnivå", value: "Elit", colorScheme: effectiveColorScheme)
                                InfoItem(label: "Fokus", value: "Fitness", colorScheme: effectiveColorScheme)
                            }
                            .padding(.top, 8)
                        }
                        .padding()
                        .background(Color.cardBackground(for: effectiveColorScheme))
                        .cornerRadius(16)
                        .padding(.horizontal)
                        
                        // Training Goals
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Image(systemName: "target")
                                    .foregroundStyle(Color.textPrimary(for: effectiveColorScheme))
                                Text("Träningsmål")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundStyle(Color.textPrimary(for: effectiveColorScheme))
                            }
                            .padding(.horizontal)
                            
                            VStack(spacing: 12) {
                                GoalRow(title: "Styrka", percentage: 27, colorScheme: effectiveColorScheme)
                                GoalRow(title: "Volym", percentage: 15, colorScheme: effectiveColorScheme)
                                GoalRow(title: "Uthållighet", percentage: 29, colorScheme: effectiveColorScheme)
                                GoalRow(title: "Cardio", percentage: 29, colorScheme: effectiveColorScheme)
                            }
                            .padding()
                            .background(Color.cardBackground(for: effectiveColorScheme))
                            .cornerRadius(16)
                            .padding(.horizontal)
                        }
                        
                        // Color Scheme Selection
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Image(systemName: "circle.lefthalf.filled")
                                    .foregroundStyle(Color.textPrimary(for: effectiveColorScheme))
                                Text("Färgschema")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundStyle(Color.textPrimary(for: effectiveColorScheme))
                            }
                            .padding(.horizontal)
                            
                            HStack(spacing: 12) {
                                ColorSchemeButton(title: "Ljust", icon: "sun.max.fill", isSelected: colorScheme == "Light", colorScheme: effectiveColorScheme) {
                                    colorScheme = "Light"
                                }
                                ColorSchemeButton(title: "Mörkt", icon: "moon.fill", isSelected: colorScheme == "Dark", colorScheme: effectiveColorScheme) {
                                    colorScheme = "Dark"
                                }
                                ColorSchemeButton(title: "System", icon: "gear", isSelected: colorScheme == "System", colorScheme: effectiveColorScheme) {
                                    colorScheme = "System"
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        // Theme Selection
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Image(systemName: "paintpalette")
                                    .foregroundStyle(Color.textPrimary(for: effectiveColorScheme))
                                Text("Välj Tema")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundStyle(Color.textPrimary(for: effectiveColorScheme))
                            }
                            .padding(.horizontal)
                            
                            Text("Anpassa appens utseende med ditt favoritfärgschema")
                                .font(.subheadline)
                                .foregroundStyle(Color.textSecondary(for: effectiveColorScheme))
                                .padding(.horizontal)
                            
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                                ForEach(themes, id: \.0) { theme in
                                    ThemeCircle(name: theme.0, color: theme.1, isSelected: selectedTheme == theme.0, colorScheme: effectiveColorScheme) {
                                        selectedTheme = theme.0
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        // Health Integration
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Image(systemName: "heart.text.square")
                                    .foregroundStyle(Color.textPrimary(for: effectiveColorScheme))
                                Text("Hälsointegration")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundStyle(Color.textPrimary(for: effectiveColorScheme))
                            }
                            .padding(.horizontal)
                            
                            VStack(spacing: 12) {
                                Text("Synka automatiskt träningsdata, steg, sömn och återhämtning från dina hälsoplattformar.")
                                    .font(.subheadline)
                                    .foregroundStyle(Color.textSecondary(for: effectiveColorScheme))
                                
                                Button(action: {}) {
                                    HStack {
                                        Image(systemName: "heart.fill")
                                        Text("Anslut hälsodata")
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color(hex: "6395B8"))
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                                }
                            }
                            .padding()
                            .background(Color.cardBackground(for: effectiveColorScheme))
                            .cornerRadius(16)
                            .padding(.horizontal)
                        }
                        
                        // Gym Settings
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Image(systemName: "mappin.circle")
                                    .foregroundStyle(Color.textPrimary(for: effectiveColorScheme))
                                Text("Aktivt Gym")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundStyle(Color.textPrimary(for: effectiveColorScheme))
                            }
                            .padding(.horizontal)
                            
                            NavigationLink(destination: Text("Gym Management")) {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text("Mitt Gym")
                                            .font(.headline)
                                            .foregroundStyle(Color.textPrimary(for: effectiveColorScheme))
                                        HStack {
                                            Image(systemName: "dumbbell.fill")
                                            Text("15 utrustning")
                                        }
                                        .font(.caption)
                                        .foregroundStyle(Color.textSecondary(for: effectiveColorScheme))
                                    }
                                    Spacer()
                                    Text("Aktivt")
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color(hex: "6395B8"))
                                        .foregroundColor(.white)
                                        .cornerRadius(4)
                                }
                                .padding()
                                .background(Color.cardBackground(for: effectiveColorScheme))
                                .cornerRadius(12)
                            }
                            .padding(.horizontal)
                        }
                        
                        // Action Buttons
                        VStack(spacing: 12) {
                            ActionButton(icon: "dumbbell.fill", title: "Mina Gym", colorScheme: effectiveColorScheme, action: {})
                            ActionButton(icon: "gearshape.fill", title: "Justera Träning", colorScheme: effectiveColorScheme, action: {})
                            ActionButton(icon: "square.and.arrow.down", title: "Exportera Övningar", colorScheme: effectiveColorScheme, action: {})
                            ActionButton(icon: "rectangle.portrait.and.arrow.right", title: "Logga ut", isDestructive: true, colorScheme: effectiveColorScheme, action: {
                                authService.signOut()
                            })
                        }
                        .padding(.horizontal)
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

struct StatItem: View {
    let icon: String
    let label: String
    let value: String
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                Text(label)
                    .font(.caption2)
            }
            .foregroundStyle(Color.textSecondary(for: colorScheme))
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(Color.textPrimary(for: colorScheme))
        }
    }
}

struct InfoItem: View {
    let label: String
    let value: String
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(Color.textSecondary(for: colorScheme))
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(Color.textPrimary(for: colorScheme))
        }
    }
}

struct GoalRow: View {
    let title: String
    let percentage: Int
    let colorScheme: ColorScheme
    
    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(Color.textPrimary(for: colorScheme))
            Spacer()
            Text("\(percentage)%")
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundStyle(Color.textPrimary(for: colorScheme))
        }
        .overlay(alignment: .leading) {
            GeometryReader { geo in
                Rectangle()
                    .fill(Color(hex: "6395B8").opacity(0.3))
                    .frame(width: geo.size.width * CGFloat(percentage) / 100)
            }
        }
    }
}

struct ColorSchemeButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let colorScheme: ColorScheme
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(isSelected ? Color.primaryColor(for: colorScheme) : Color.textSecondary(for: colorScheme))
                Text(title)
                    .font(.caption)
                    .foregroundColor(isSelected ? Color.textPrimary(for: colorScheme) : Color.textSecondary(for: colorScheme))
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? Color.primaryColor(for: colorScheme).opacity(0.2) : Color.cardBackground(for: colorScheme))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.primaryColor(for: colorScheme) : Color.textSecondary(for: colorScheme).opacity(0.2), lineWidth: isSelected ? 2 : 1)
            )
        }
    }
}

struct ThemeCircle: View {
    let name: String
    let color: Color
    let isSelected: Bool
    let colorScheme: ColorScheme
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Circle()
                    .fill(color)
                    .frame(width: 60, height: 60)
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: isSelected ? 3 : 0)
                    )
                    .overlay(
                        isSelected ? Image(systemName: "checkmark")
                            .foregroundColor(.white)
                            .font(.title3)
                            .fontWeight(.bold) : nil
                    )
                
                Text(name)
                    .font(.caption)
                    .foregroundStyle(isSelected ? .white : Color.textSecondary(for: colorScheme))
            }
        }
    }
}

struct ActionButton: View {
    let icon: String
    let title: String
    var isDestructive: Bool = false
    let colorScheme: ColorScheme
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                Text(title)
                Spacer()
            }
            .padding()
            .background(isDestructive ? Color.red.opacity(0.1) : Color.cardBackground(for: colorScheme))
            .foregroundColor(isDestructive ? .red : Color.textPrimary(for: colorScheme))
            .cornerRadius(12)
        }
    }
}
