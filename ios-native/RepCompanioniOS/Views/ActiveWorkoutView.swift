import SwiftUI
import SwiftData

struct ActiveWorkoutView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    
    @State private var currentExerciseIndex = 0
    @State private var currentSetIndex = 0
    @State private var isResting = false
    @State private var restTimeRemaining = 90
    @State private var weight = ""
    @State private var reps = ""
    @State private var showCompleteDialog = false
    
    let session: WorkoutSession
    let template: ProgramTemplate?
    
    @Query private var exerciseLogs: [ExerciseLog]
    
    init(session: WorkoutSession, template: ProgramTemplate?) {
        self.session = session
        self.template = template
        
        // Query exercise logs for this session
        // Use local variable to capture session.id for predicate
        let sessionId = session.id
        self._exerciseLogs = Query(
            filter: #Predicate<ExerciseLog> { log in
                log.workoutSessionId == sessionId
            },
            sort: [SortDescriptor(\ExerciseLog.createdAt)]
        )
    }
    
    private var currentExercise: ProgramTemplateExercise? {
        guard let template = template,
              currentExerciseIndex < template.exercises.count else { return nil }
        return template.exercises[currentExerciseIndex]
    }
    
    private var completedSets: Int {
        guard let exercise = currentExercise else { return 0 }
        return exerciseLogs.filter { log in
            log.exerciseTitle == exercise.exerciseName && log.completed
        }.count
    }
    
    private var totalSets: Int {
        template?.exercises.reduce(0) { $0 + $1.targetSets } ?? 0
    }
    
    private var completedTotalSets: Int {
        exerciseLogs.filter { $0.completed }.count
    }
    
    // Get previous set values for current exercise (to pre-fill inputs)
    private var previousSet: ExerciseLog? {
        guard let exercise = currentExercise else { return nil }
        // Get the most recent completed set for this specific exercise
        return exerciseLogs
            .filter { 
                $0.exerciseTitle == exercise.exerciseName && 
                $0.completed &&
                $0.workoutSessionId == session.id
            }
            .sorted { $0.setNumber > $1.setNumber }
            .first
    }
    
    // Extract minimum reps from reps string (e.g., "8-10" -> 8, "10" -> 10)
    private func getMinimumReps(from repsString: String) -> Int {
        // Handle ranges like "8-10" -> return 8
        if repsString.contains("-") {
            let components = repsString.split(separator: "-")
            if components.count == 2,
               let min = Int(components[0].trimmingCharacters(in: .whitespaces)) {
                return min
            }
        }
        
        // Handle single number like "10"
        if let reps = Int(repsString.trimmingCharacters(in: .whitespaces)) {
            return reps
        }
        
        // Default fallback
        return 8
    }
    
    // Get minimum weight from exercise (if multiple weights exist, use lowest)
    private func getMinimumWeight(from exercise: ProgramTemplateExercise) -> Int? {
        // If exercise has a target weight, use that
        if let targetWeight = exercise.targetWeight {
            return targetWeight
        }
        
        // Otherwise, check previous sets for this exercise
        if let previousSet = previousSet, let previousWeight = previousSet.weight {
            return previousWeight
        }
        
        return nil
    }
    
    // Pre-fill weight and reps when exercise or set changes
    private func prefillInputs() {
        guard let exercise = currentExercise else {
            weight = ""
            reps = ""
            return
        }
        
        // Check if there's a previous set for this exercise
        let previousSetForExercise = previousSet
        
        // Use previous set values if available, otherwise use minimum target values
        if let previousSet = previousSetForExercise {
            // Use previous set's values (user likely wants to repeat same weight/reps)
            if let previousWeight = previousSet.weight {
                weight = String(previousWeight)
            } else {
                // No previous weight, use minimum target weight
                weight = getMinimumWeight(from: exercise).map { String($0) } ?? ""
            }
            
            if let previousReps = previousSet.reps {
                reps = String(previousReps)
            } else {
                // No previous reps, use minimum target reps
                reps = String(getMinimumReps(from: exercise.targetReps))
            }
        } else {
            // First set of this exercise - use minimum target values from exercise template
            // For weight: use targetWeight if available, otherwise empty
            if let targetWeight = exercise.targetWeight {
                weight = String(targetWeight)
            } else {
                weight = ""
            }
            
            // For reps: always use minimum from targetReps string
            reps = String(getMinimumReps(from: exercise.targetReps))
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground(for: colorScheme).ignoresSafeArea()
                
                if isResting {
                    RestView(
                        timeRemaining: $restTimeRemaining,
                        colorScheme: colorScheme,
                        onComplete: handleRestComplete,
                        onSkip: handleSkipRest
                    )
                } else {
                    WorkoutView()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Avsluta") {
                        showCompleteDialog = true
                    }
                    .foregroundColor(.red)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Text("\(completedTotalSets)/\(totalSets)")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
            }
        }
        .onAppear {
            // Pre-fill inputs when view first appears
            prefillInputs()
        }
        .onChange(of: currentExerciseIndex) { oldIndex, newIndex in
            // When exercise changes, reset set index and pre-fill with new exercise's values
            if oldIndex != newIndex {
                currentSetIndex = 0
                prefillInputs()
            }
        }
        .onChange(of: currentSetIndex) { oldIndex, newIndex in
            // When set index changes (next set of same exercise), pre-fill with previous set's values
            if oldIndex != newIndex {
                prefillInputs()
            }
        }
        .onChange(of: exerciseLogs.count) { _, _ in
            // When exercise logs change (new set completed), update pre-fill for next set
            // This ensures we get the latest previous set values
            if !isResting {
                prefillInputs()
            }
        }
        .alert("Avsluta pass?", isPresented: $showCompleteDialog) {
            Button("Avbryt", role: .cancel) { }
            Button("Avsluta", role: .destructive) {
                completeSession()
            }
        } message: {
            Text("Vill du avsluta detta träningspass?")
        }
    }
    
    @ViewBuilder
    private func WorkoutView() -> some View {
        ScrollView {
            VStack(spacing: 24) {
                // Progress
                VStack(spacing: 8) {
                    ProgressView(value: Double(completedTotalSets), total: Double(totalSets))
                        .progressViewStyle(LinearProgressViewStyle(tint: .accentBlue))
                    
                    Text("Set \(completedTotalSets + 1) av \(totalSets)")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
                .padding(.horizontal)
                
                // Current Exercise
                if let exercise = currentExercise {
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(exercise.exerciseName)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color.textPrimary(for: colorScheme))
                            
                            Text("Övning \(currentExerciseIndex + 1) av \(template?.exercises.count ?? 0)")
                                .font(.subheadline)
                                .foregroundColor(Color.textSecondary(for: colorScheme))
                            
                            Text("Set \(currentSetIndex + 1) av \(exercise.targetSets)")
                                .font(.subheadline)
                                .foregroundColor(.accentBlue)
                        }
                        
                        // Target info
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Mål")
                                .font(.headline)
                                .foregroundColor(Color.textPrimary(for: colorScheme))
                            
                            HStack {
                                Text("Reps:")
                                Spacer()
                                Text(exercise.targetReps)
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(Color.textSecondary(for: colorScheme))
                            
                            if let targetWeight = exercise.targetWeight {
                                HStack {
                                    Text("Vikt:")
                                    Spacer()
                                    Text("\(targetWeight) kg")
                                        .fontWeight(.semibold)
                                }
                                .foregroundColor(Color.textSecondary(for: colorScheme))
                            }
                        }
                        .padding()
                        .background(Color.cardBackground(for: colorScheme))
                        .cornerRadius(12)
                        
                        // Input fields
                        VStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Vikt (kg)")
                                    .font(.subheadline)
                                    .foregroundColor(Color.textPrimary(for: colorScheme))
                                
                                TextField("0", text: $weight)
                                    .keyboardType(.decimalPad)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Repetitioner")
                                    .font(.subheadline)
                                    .foregroundColor(Color.textPrimary(for: colorScheme))
                                
                                TextField(exercise.targetReps, text: $reps)
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                        }
                        
                        // Complete set button
                        Button(action: completeSet) {
                            Text("Set avklarat")
                                .font(.headline)
                                .fontWeight(.bold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.accentBlue)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                        .disabled(weight.isEmpty || reps.isEmpty)
                    }
                    .padding()
                    .background(Color.cardBackground(for: colorScheme))
                    .cornerRadius(16)
                    .padding(.horizontal)
                }
            }
        }
    }
    
    private func completeSet() {
        guard let exercise = currentExercise,
              let weightValue = Double(weight),
              let repsValue = Int(reps) else { return }
        
        // Create exercise log
        let log = ExerciseLog(
            workoutSessionId: session.id,
            exerciseKey: exercise.exerciseKey,
            exerciseTitle: exercise.exerciseName,
            exerciseOrderIndex: currentExerciseIndex,
            setNumber: currentSetIndex + 1,
            weight: Int(weightValue),
            reps: repsValue,
            completed: true
        )
        
        modelContext.insert(log)
        
        // Update exercise stats
        do {
            try ExerciseStatsService.shared.updateStats(
                from: log,
                session: session,
                modelContext: modelContext
            )
        } catch {
            print("Error updating exercise stats: \(error)")
        }
        
        // Check if this was the last set of the exercise
        if currentSetIndex >= exercise.targetSets - 1 {
            // Move to next exercise or finish
            if currentExerciseIndex < (template?.exercises.count ?? 0) - 1 {
                currentExerciseIndex += 1
                currentSetIndex = 0
                isResting = true
                restTimeRemaining = 120 // 2 minutes between exercises
                // Pre-fill inputs for new exercise (will be called after rest)
            } else {
                // Workout complete!
                completeSession()
                return
            }
        } else {
            // Next set of same exercise
            currentSetIndex += 1
            isResting = true
            restTimeRemaining = 90 // 90 seconds between sets
            // Pre-fill inputs for next set (will be called after rest)
        }
    }
    
    private func handleRestComplete() {
        isResting = false
        prefillInputs()
    }
    
    private func handleSkipRest() {
        isResting = false
        prefillInputs()
    }
    
    private func completeSession() {
        // Update session status
        session.status = "completed"
        session.completedAt = Date()
        
        try? modelContext.save()
        dismiss()
    }
}

struct RestView: View {
    @Binding var timeRemaining: Int
    let colorScheme: ColorScheme
    let onComplete: () -> Void
    let onSkip: () -> Void
    
    @State private var timer: Timer?
    
    var body: some View {
        VStack(spacing: 32) {
            Text("Vila")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(Color.textPrimary(for: colorScheme))
            
            Text("\(timeRemaining)")
                .font(.system(size: 72, weight: .bold, design: .rounded))
                .foregroundColor(.accentBlue)
            
            VStack(spacing: 16) {
                Button("Skippa vila") {
                    timer?.invalidate()
                    onSkip()
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.gray.opacity(0.3))
                .foregroundColor(Color.textPrimary(for: colorScheme))
                .cornerRadius(12)
            }
        }
        .padding()
        .onAppear {
            startTimer()
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                timer?.invalidate()
                onComplete()
            }
        }
    }
}
