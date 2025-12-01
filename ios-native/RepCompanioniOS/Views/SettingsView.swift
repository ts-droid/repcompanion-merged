import SwiftUI

/// Settings view for configuring integrations and services
struct SettingsView: View {
    @StateObject private var healthKitService = HealthKitService.shared
    @StateObject private var notificationService = NotificationService.shared
    @StateObject private var cloudKitService = CloudKitSyncService.shared
    
    @State private var showHealthKitAlert = false
    @State private var showNotificationAlert = false
    @State private var isSyncing = false
    
    var body: some View {
        NavigationView {
            List {
                // HealthKit Integration
                Section("Hälsodata") {
                    HStack {
                        Image(systemName: "heart.text.square.fill")
                            .foregroundColor(.red)
                        Text("Apple Health")
                        Spacer()
                        if healthKitService.isAuthorized {
                            Text("Aktiverad")
                                .foregroundColor(.green)
                        } else {
                            Text("Inaktiverad")
                                .foregroundColor(.gray)
                        }
                    }
                    
                    if !healthKitService.isAuthorized {
                        Button("Aktivera HealthKit") {
                            Task {
                                do {
                                    try await healthKitService.requestAuthorization()
                                } catch {
                                    showHealthKitAlert = true
                                }
                            }
                        }
                    }
                    
                    Button("Synka hälsodata") {
                        Task {
                            isSyncing = true
                            do {
                                try await healthKitService.syncToServer()
                            } catch {
                                showHealthKitAlert = true
                            }
                            isSyncing = false
                        }
                    }
                    .disabled(isSyncing || !healthKitService.isAuthorized)
                }
                
                // Notifications
                Section("Notifikationer") {
                    HStack {
                        Image(systemName: "bell.fill")
                            .foregroundColor(.blue)
                        Text("Push-notifikationer")
                        Spacer()
                        if notificationService.authorizationStatus == .authorized {
                            Text("Aktiverad")
                                .foregroundColor(.green)
                        } else {
                            Text("Inaktiverad")
                                .foregroundColor(.gray)
                        }
                    }
                    
                    if notificationService.authorizationStatus != .authorized {
                        Button("Aktivera notifikationer") {
                            Task {
                                do {
                                    try await notificationService.requestAuthorization()
                                } catch {
                                    showNotificationAlert = true
                                }
                            }
                        }
                    }
                }
                
                // Cloud Sync
                Section("Synkning") {
                    HStack {
                        Image(systemName: "icloud.fill")
                            .foregroundColor(.blue)
                        Text("CloudKit-synkning")
                        Spacer()
                        switch cloudKitService.syncStatus {
                        case .idle:
                            Text("Väntar")
                                .foregroundColor(.gray)
                        case .syncing:
                            ProgressView()
                        case .success:
                            Text("Synkad")
                                .foregroundColor(.green)
                        case .error:
                            Text("Fel")
                                .foregroundColor(.red)
                        }
                    }
                    
                    if cloudKitService.lastSyncDate != nil {
                        Text("Senast synkad: \(cloudKitService.lastSyncDate!, style: .relative)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Button("Synka nu") {
                        Task {
                            // TODO: Pass modelContext
                            // try await cloudKitService.performFullSync(modelContext: modelContext)
                        }
                    }
                }
                
                // Exercise Catalog
                Section("Övningskatalog") {
                    HStack {
                        Image(systemName: "list.bullet.rectangle")
                            .foregroundColor(.blue)
                        Text("Övningar")
                        Spacer()
                        if ExerciseCatalogService.shared.lastSyncDate != nil {
                            Text("Synkad")
                                .font(.caption)
                                .foregroundColor(.green)
                        } else {
                            Text("Ej synkad")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    
                    NavigationLink(destination: ExerciseListView()) {
                        HStack {
                            Image(systemName: "magnifyingglass")
                            Text("Bläddra övningar")
                        }
                    }
                    
                    Button("Synka övningskatalog") {
                        Task {
                            // TODO: Pass modelContext
                            // try await ExerciseCatalogService.shared.syncExercises(modelContext: modelContext)
                        }
                    }
                }
                
                // Social Features
                Section("Social") {
                    NavigationLink(destination: ChallengesView()) {
                        HStack {
                            Image(systemName: "trophy.fill")
                                .foregroundColor(.yellow)
                            Text("Utmaningar")
                        }
                    }
                    
                    NavigationLink(destination: LeaderboardView()) {
                        HStack {
                            Image(systemName: "chart.bar.fill")
                                .foregroundColor(.blue)
                            Text("Topplista")
                        }
                    }
                }
                
                // Admin Section (Dev Only)
                if AuthService.shared.currentUserEmail == "dev@recompute.it" {
                    Section("Admin") {
                        NavigationLink(destination: AdminView()) {
                            HStack {
                                Image(systemName: "shield.checkered")
                                    .foregroundColor(.red)
                                Text("Godkänn övningar & utrustning")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Inställningar")
            .alert("HealthKit-fel", isPresented: $showHealthKitAlert) {
                Button("OK") { }
            } message: {
                Text("Kunde inte aktivera HealthKit. Kontrollera att appen har behörighet i Inställningar.")
            }
            .alert("Notifikationsfel", isPresented: $showNotificationAlert) {
                Button("OK") { }
            } message: {
                Text("Kunde inte aktivera notifikationer. Kontrollera att appen har behörighet i Inställningar.")
            }
        }
    }
}

struct ChallengesView: View {
    @StateObject private var socialService = SocialService.shared
    @State private var isLoading = false
    
    var body: some View {
        List {
            ForEach(socialService.activeChallenges) { challenge in
                VStack(alignment: .leading, spacing: 8) {
                    Text(challenge.title)
                        .font(.headline)
                    Text(challenge.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    HStack {
                        Text("\(challenge.participants) deltagare")
                            .font(.caption)
                        Spacer()
                        if challenge.isParticipating {
                            Text("Deltar")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("Utmaningar")
        .task {
            isLoading = true
            do {
                try await socialService.fetchChallenges()
            } catch {
                print("Error fetching challenges: \(error)")
            }
            isLoading = false
        }
    }
}

struct LeaderboardView: View {
    var body: some View {
        Text("Topplista kommer snart")
            .navigationTitle("Topplista")
    }
}

