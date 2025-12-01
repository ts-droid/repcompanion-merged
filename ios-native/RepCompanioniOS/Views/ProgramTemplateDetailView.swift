import SwiftUI
import SwiftData

/// View for displaying program template details with all exercises
struct ProgramTemplateDetailView: View {
    let template: ProgramTemplate
    let onEdit: (() -> Void)?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.modelContext) private var modelContext
    
    init(template: ProgramTemplate, onEdit: (() -> Void)? = nil) {
        self.template = template
        self.onEdit = onEdit
    }
    
    // Query to fetch exercises for this template
    @Query private var allExercises: [ProgramTemplateExercise]
    
    private var exercises: [ProgramTemplateExercise] {
        allExercises.filter { $0.templateId == template.id }
            .sorted { $0.orderIndex < $1.orderIndex }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground(for: colorScheme).ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Header Info
                        VStack(alignment: .leading, spacing: 12) {
                            Text(template.templateName)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundStyle(Color.textPrimary(for: colorScheme))
                            
                            if let muscleFocus = template.muscleFocus {
                                Text(muscleFocus)
                                    .font(.subheadline)
                                    .foregroundStyle(Color.textSecondary(for: colorScheme))
                            }
                            
                            HStack(spacing: 16) {
                                if let dayOfWeek = template.dayOfWeek {
                                    Label(getDayName(dayOfWeek), systemImage: "calendar")
                                        .font(.caption)
                                        .foregroundStyle(Color.textSecondary(for: colorScheme))
                                }
                                
                                if let duration = template.estimatedDurationMinutes {
                                    Label("\(duration) min", systemImage: "clock")
                                        .font(.caption)
                                        .foregroundStyle(Color.textSecondary(for: colorScheme))
                                }
                                
                                Label("\(exercises.count) övningar", systemImage: "dumbbell.fill")
                                    .font(.caption)
                                    .foregroundStyle(Color.textSecondary(for: colorScheme))
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.cardBackground(for: colorScheme))
                        .cornerRadius(12)
                        
                        // Exercises List
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Övningar")
                                .font(.headline)
                                .foregroundStyle(Color.textPrimary(for: colorScheme))
                            
                            if exercises.isEmpty {
                                VStack(spacing: 12) {
                                    Image(systemName: "dumbbell.fill")
                                        .font(.system(size: 40))
                                        .foregroundStyle(Color.textSecondary(for: colorScheme))
                                    Text("Inga övningar")
                                        .font(.subheadline)
                                        .foregroundStyle(Color.textSecondary(for: colorScheme))
                                    Text("Detta pass har inga övningar ännu")
                                        .font(.caption)
                                        .foregroundStyle(Color.textSecondary(for: colorScheme).opacity(0.7))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 40)
                            } else {
                                ForEach(Array(exercises.enumerated()), id: \.element.id) { index, exercise in
                                    ProgramExerciseRow(
                                        exercise: exercise,
                                        number: index + 1,
                                        colorScheme: colorScheme
                                    )
                                }
                            }
                        }
                        .padding()
                        .background(Color.cardBackground(for: colorScheme))
                        .cornerRadius(12)
                    }
                    .padding()
                }
            }
            .navigationTitle("Passdetaljer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Stäng") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Redigera") {
                        onEdit?()
                    }
                }
            }
        }
    }
    
    private func getDayName(_ dayOfWeek: Int) -> String {
        let days = ["", "Måndag", "Tisdag", "Onsdag", "Torsdag", "Fredag", "Lördag", "Söndag"]
        return days[safe: dayOfWeek] ?? ""
    }
}

struct ProgramExerciseRow: View {
    let exercise: ProgramTemplateExercise
    let number: Int
    let colorScheme: ColorScheme
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Exercise number
            Text("\(number)")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundStyle(Color.accentBlue)
                .frame(width: 30, height: 30)
                .background(Color.accentBlue.opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 6) {
                Text(exercise.exerciseName)
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary(for: colorScheme))
                
                HStack(spacing: 12) {
                    Label("\(exercise.targetSets) set", systemImage: "repeat")
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary(for: colorScheme))
                    
                    Label(exercise.targetReps, systemImage: "number")
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary(for: colorScheme))
                    
                    if let weight = exercise.targetWeight {
                        Label("\(weight) kg", systemImage: "scalemass")
                            .font(.caption)
                            .foregroundStyle(Color.textSecondary(for: colorScheme))
                    }
                }
                
                if !exercise.requiredEquipment.isEmpty {
                    Text("Utrustning: \(exercise.requiredEquipment.joined(separator: ", "))")
                        .font(.caption2)
                        .foregroundStyle(Color.textSecondary(for: colorScheme).opacity(0.8))
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color.appBackground(for: colorScheme))
        .cornerRadius(8)
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

