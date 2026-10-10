//
//  FTCTeamHubApp.swift
//  FTCTeamHub
//

import SwiftUI
import SwiftData
import FirebaseCore
import GoogleSignIn

@main
struct FTCTeamHubApp: App {

    /// Bump this string any time you need every install to start with an empty local DB.
    private static let storeName = "FTCTeamHub.fresh2026b"

    let container: ModelContainer = {
        let schema = Schema([
            AppUser.self, TaskItem.self, NotebookEntry.self,
            TestRunRecord.self, Idea.self, ActivityEvent.self, TrackedTeam.self,
            Battery.self, ChecklistRun.self, InventoryItem.self,
            TeamSettings.self, Sponsor.self, BudgetExpense.self,
            ScoringElement.self, ScoutingReport.self,
            TeamCalendarEvent.self
        ])
        let config = ModelConfiguration(
            Self.storeName,
            schema: schema,
            isStoredInMemoryOnly: false
        )
        return try! ModelContainer(for: schema, configurations: [config])
    }()

    private let scoutAPI: FTCScoutAPIServicing = LiveFTCScoutAPIClient()
    private let syncService = FirebaseSyncService()
    private let chatService = ChatService()

    @AppStorage("accentColorRaw") private var accentColorRaw: String = AvatarColor.blue.rawValue
    @AppStorage("didForceWipe.v2026b") private var didForceWipe = false

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.ftcScoutAPI, scoutAPI)
                .environment(\.syncService, syncService)
                .environment(\.chatService, chatService)
                .tint((AvatarColor(rawValue: accentColorRaw) ?? .blue).color)
                .onAppear {
                    forceLocalWipeIfNeeded()
                    NotificationScheduler.requestAuthorizationIfNeeded()
                    seedDefaultScoringElementsIfNeeded()
                    SeasonCalendarSeeder.seedIfNeeded(context: container.mainContext)
                }
                .onOpenURL { url in
                    _ = GIDSignIn.sharedInstance.handle(url)
                }
        }
        .modelContainer(container)
    }

    /// One-time wipe of local season data (not roster login session).
    /// Still need to clear Firestore in Console or old cloud docs will reappear after login.
    private func forceLocalWipeIfNeeded() {
        guard !didForceWipe else { return }
        do {
            try DataResetManager.wipeAllLocalData(context: container.mainContext, includeRoster: true)
            didForceWipe = true
        } catch {
            // If wipe fails, still mark so we do not loop; store name change already isolates data.
            didForceWipe = true
        }
    }

    private func seedDefaultScoringElementsIfNeeded() {
        let context = container.mainContext
        let descriptor = FetchDescriptor<ScoringElement>()
        guard let count = try? context.fetchCount(descriptor), count == 0 else { return }

        let defaults: [(String, ScoringPhase, Int)] = [
            ("Leave / Depart Start", .autonomous, 0),
            ("Score Game Element (Auto)", .autonomous, 0),
            ("Score Game Element (TeleOp)", .teleop, 0),
            ("Cycle Bonus", .teleop, 0),
            ("Park", .endgame, 0),
            ("Climb / Hang", .endgame, 0)
        ]
        for (index, entry) in defaults.enumerated() {
            context.insert(ScoringElement(name: entry.0, phase: entry.1, pointValue: entry.2, sortOrder: index))
        }
        try? context.save()
    }
}

// MARK: - Environment keys

private struct FTCScoutAPIKey: EnvironmentKey {
    static let defaultValue: FTCScoutAPIServicing = LiveFTCScoutAPIClient()
}

private struct SyncServiceKey: EnvironmentKey {
    static let defaultValue: FirebaseSyncService? = nil
}

private struct ChatServiceKey: EnvironmentKey {
    static let defaultValue: ChatService? = nil
}

extension EnvironmentValues {
    var ftcScoutAPI: FTCScoutAPIServicing {
        get { self[FTCScoutAPIKey.self] }
        set { self[FTCScoutAPIKey.self] = newValue }
    }
    var syncService: FirebaseSyncService? {
        get { self[SyncServiceKey.self] }
        set { self[SyncServiceKey.self] = newValue }
    }
    var chatService: ChatService? {
        get { self[ChatServiceKey.self] }
        set { self[ChatServiceKey.self] = newValue }
    }
}

// MARK: - Root router

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.syncService) private var syncService
    @State private var authManager: AuthenticationManager?

    var body: some View {
        Group {
            if let authManager {
                if authManager.currentUser != nil {
                    MainTabView()
                        .environment(authManager)
                        .transition(.opacity)
                } else {
                    LoginView()
                        .environment(authManager)
                        .transition(.opacity)
                }
            } else {
                ProgressView()
            }
        }
        .animation(.easeInOut(duration: 0.2), value: authManager?.currentUser?.id)
        .onAppear {
            if authManager == nil {
                let manager = AuthenticationManager(modelContext: modelContext, syncService: syncService)
                authManager = manager
                Task { await manager.restoreSession() }
            }
        }
        .onChange(of: authManager?.currentUser?.id) { _, userID in
            if userID != nil {
                syncService?.start(modelContext: modelContext)
                syncService?.attachSeasonEventSync(modelContext: modelContext)
            } else {
                syncService?.detachSeasonEventSync()
                syncService?.stop()
            }
        }
    }
}

// MARK: - Main TabView

struct MainTabView: View {
    @State private var router = TabRouter()
    @State private var showFTCAI = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            TabView(selection: Binding(get: { router.rootSelection }, set: { router.selectRoot($0) })) {
                DashboardTabView()
                    .tag(RootTab.dashboard)
                    .tabItem { Label("Dashboard", systemImage: "square.grid.2x2.fill") }

                WorkHubTabView()
                    .tag(RootTab.work)
                    .tabItem { Label("Build", systemImage: "hammer.fill") }

                PitOpsTabView()
                    .tag(RootTab.pitOps)
                    .tabItem { Label("Pit Ops", systemImage: "wrench.and.screwdriver.fill") }

                LiveDataTabView()
                    .tag(RootTab.scouting)
                    .tabItem { Label("Scout", systemImage: "antenna.radiowaves.left.and.right") }

                TeamHubTabView()
                    .tag(RootTab.team)
                    .tabItem { Label("Team", systemImage: "gearshape.fill") }
            }
            .environment(router)

            FloatingFTCAIButton(isPresented: $showFTCAI)
                .padding(.trailing, 16)
                .padding(.bottom, 56)
        }
        .sheet(isPresented: $showFTCAI) {
            FTCAISheet()
        }
    }
}

#Preview {
    let container = makePreviewContainer()
    let authManager = AuthenticationManager(modelContext: container.mainContext)
    MainTabView()
        .modelContainer(container)
        .environment(authManager)
        .environment(\.ftcScoutAPI, LiveFTCScoutAPIClient())
}
