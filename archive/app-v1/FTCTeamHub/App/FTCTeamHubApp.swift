import SwiftUI
import SwiftData
import FirebaseCore
import GoogleSignIn

@main
struct FTCTeamHubApp: App {

    /// New store = new empty local database file.
    private static let storeName = "FTCTeamHub.clean2026c"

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
    /// Bump the suffix whenever you need the wipe to run again on every device.
    @AppStorage("didFullSeasonWipe.v2026c") private var didFullSeasonWipe = false

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView(didFullSeasonWipe: $didFullSeasonWipe)
                .environment(\.ftcScoutAPI, scoutAPI)
                .environment(\.syncService, syncService)
                .environment(\.chatService, chatService)
                .tint((AvatarColor(rawValue: accentColorRaw) ?? .blue).color)
                .onAppear {
                    // Local wipe immediately (before any UI reads data).
                    if !didFullSeasonWipe {
                        try? DataResetManager.wipeAllLocalData(
                            context: container.mainContext,
                            includeRoster: true
                        )
                    }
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

// MARK: - Root

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.syncService) private var syncService
    @Binding var didFullSeasonWipe: Bool
    @State private var authManager: AuthenticationManager?
    @State private var isWipingCloud = false
    @State private var wipeMessage: String?

    var body: some View {
        Group {
            if isWipingCloud {
                VStack(spacing: 16) {
                    ProgressView()
                    Text("Clearing old team data…")
                        .font(.headline)
                    Text("Removing previous tasks, chat, notebook, and cloud copies.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            } else if let authManager {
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
        .overlay(alignment: .bottom) {
            if let wipeMessage {
                Text(wipeMessage)
                    .font(.caption)
                    .padding(10)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.bottom, 24)
            }
        }
        .onAppear {
            if authManager == nil {
                let manager = AuthenticationManager(modelContext: modelContext, syncService: syncService)
                authManager = manager
                Task { await manager.restoreSession() }
            }
        }
        .onChange(of: authManager?.currentUser?.id) { _, userID in
            if userID != nil {
                Task { await startSyncAfterOptionalCloudWipe() }
            } else {
                syncService?.detachSeasonEventSync()
                syncService?.stop()
            }
        }
    }

    /// Wipe Firestore once, then start listeners so old docs never reappear.
    private func startSyncAfterOptionalCloudWipe() async {
        guard let syncService else { return }

        if !didFullSeasonWipe {
            isWipingCloud = true
            wipeMessage = nil
            do {
                // Local again (in case anything was restored).
                try DataResetManager.wipeAllLocalData(context: modelContext, includeRoster: true)
                // Cloud — this is what was bringing old data back.
                try await CloudWipeService.wipeAllTeamCollections()
                SeasonCalendarSeeder.seedIfNeeded(context: modelContext)
                didFullSeasonWipe = true
                wipeMessage = "All old data cleared."
            } catch {
                wipeMessage = "Cloud wipe issue: \(error.localizedDescription). Delete collections in Firebase Console if needed."
                // Still mark local wipe done so UI is usable; user can fix cloud in Console.
                didFullSeasonWipe = true
            }
            isWipingCloud = false
        }

        syncService.start(modelContext: modelContext)
        syncService.attachSeasonEventSync(modelContext: modelContext)
    }
}

// MARK: - Main tabs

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
