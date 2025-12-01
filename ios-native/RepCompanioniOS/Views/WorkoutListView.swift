import SwiftUI
import SwiftData

struct WorkoutListView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.modelContext) private var modelContext
    @StateObject private var authService = AuthService.shared
    
    @Query private var programTemplates: [ProgramTemplate]
    @Query private var templateExercises: [ProgramTemplateExercise]
    @Query private var userProfiles: [UserProfile]
    
    @State private var selectedTemplate: ProgramTemplate?
    @State private var showTemplateDetail = false
    @State private var showEditTemplate = false
    
    private var currentProfile: UserProfile? {
        guard let userId = authService.currentUserId else { return nil }
        return userProfiles.first { $0.userId == userId }
    }
    
    private var sortedTemplates: [ProgramTemplate] {
        programTemplates.sorted { template1, template2 in
            let day1 = template1.dayOfWeek ?? 0
            let day2 = template2.dayOfWeek ?? 0
            if day1 != day2 {
                return day1 < day2
            }
            return template1.templateName < template2.templateName
        }
    }
    
    private var currentPassNumber: Int {
        currentProfile?.currentPassNumber ?? 1
    }
    
    private func getExerciseCount(for template: ProgramTemplate) -> Int {
        templateExercises.filter { $0.templateId == template.id }.count
    }
    
    private func getDayName(_ dayOfWeek: Int?) -> String {
        guard let dayOfWeek = dayOfWeek, dayOfWeek >= 1, dayOfWeek <= 7 else { return "" }
        let days = ["", "Mån", "Tis", "Ons", "Tors", "Fre", "Lör", "Sön"]
        return days[dayOfWeek]
    }
    
    private func isNextTemplate(_ template: ProgramTemplate) -> Bool {
        guard let profile = currentProfile else { return false }
        let templateIndex = sortedTemplates.firstIndex(of: template) ?? 0
        let expectedIndex = (profile.currentPassNumber - 1) % max(sortedTemplates.count, 1)
        return templateIndex == expectedIndex
    }
    
    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {
                Color.appBackground(for: colorScheme).ignoresSafeArea()
                
                VStack(alignment: .leading) {
                    // Header
                    HStack {
                        Text("Träningsprogram")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(Color.textPrimary(for: colorScheme))
                        Spacer()
                        Text("Pass 1/4")
                            .font(.subheadline)
                            .foregroundStyle(Color.textSecondary(for: colorScheme))
                    }
                    .padding()
                    
                    ScrollView {
                        VStack(spacing: 12) {
                            if sortedTemplates.isEmpty {
                                VStack(spacing: 16) {
                                    Image(systemName: "dumbbell.fill")
                                        .font(.system(size: 50))
                                        .foregroundStyle(Color.textSecondary(for: colorScheme))
                                    Text("Inga träningsprogram")
                                        .font(.headline)
                                        .foregroundStyle(Color.textPrimary(for: colorScheme))
                                    Text("Generera ett träningsprogram för att komma igång")
                                        .font(.subheadline)
                                        .foregroundStyle(Color.textSecondary(for: colorScheme))
                                        .multilineTextAlignment(.center)
                                }
                                .padding()
                                .padding(.top, 50)
                            } else {
                                ForEach(sortedTemplates, id: \.id) { template in
                                    ProgramTemplateCard(
                                        template: template,
                                        exerciseCount: getExerciseCount(for: template),
                                        isNext: isNextTemplate(template),
                                        dayName: getDayName(template.dayOfWeek),
                                        colorScheme: colorScheme,
                                        onView: {
                                            selectedTemplate = template
                                            showTemplateDetail = true
                                        }
                                    )
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 100)
                    }
                }
                
                // Floating Action Button
                Button(action: {
                    // Start workout action
                }) {
                    Text("Starta pass")
                        .font(.headline)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "6395B8"))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showTemplateDetail) {
                if let template = selectedTemplate {
                    ProgramTemplateDetailView(
                        template: template,
                        onEdit: {
                            showTemplateDetail = false
                            showEditTemplate = true
                        }
                    )
                }
            }
            .sheet(isPresented: $showEditTemplate) {
                if let template = selectedTemplate {
                    EditProgramTemplateView(template: template)
                }
            }
        }
    }
}

struct ProgramTemplateCard: View {
    let template: ProgramTemplate
    let exerciseCount: Int
    let isNext: Bool
    let dayName: String
    let colorScheme: ColorScheme
    let onView: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(template.templateName)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundStyle(Color.textPrimary(for: colorScheme))
                    
                    if isNext {
                        Text("Nästa")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(hex: "6395B8").opacity(0.3))
                            .foregroundColor(Color(hex: "6395B8"))
                            .cornerRadius(4)
                    }
                }
                
                HStack(spacing: 4) {
                    if !dayName.isEmpty {
                        Text(dayName)
                    }
                    if !dayName.isEmpty {
                        Text("•")
                            .foregroundStyle(Color.textSecondary(for: colorScheme))
                    }
                    Text("\(exerciseCount) övningar")
                    if let duration = template.estimatedDurationMinutes {
                        Text("•")
                            .foregroundStyle(Color.textSecondary(for: colorScheme))
                        Text("\(duration) min")
                    }
                }
                .font(.subheadline)
                .foregroundStyle(Color.textSecondary(for: colorScheme))
            }
            
            Spacer()
            
            Button("Visa") {
                onView()
            }
            .font(.subheadline)
            .foregroundColor(Color.textPrimary(for: colorScheme))
        }
        .padding()
        .background(Color.cardBackground(for: colorScheme))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isNext ? Color(hex: "6395B8") : Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}
