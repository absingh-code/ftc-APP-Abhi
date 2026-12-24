import SwiftUI
import SwiftData

@MainActor
struct ContentView: View {
    @Environment(AuthenticationViewModel.self) private var auth
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var splashVisible: Bool
    @State private var splashStart = Date()
    @AppStorage("legalConsentVersion") private var legalConsentVersion = 0

    /// Real launches must accept the bundled Privacy Policy and Terms of Use
    /// once per install. UI-testing launches use fixture accounts and skip it.
    private var needsLegalConsent: Bool {
        legalConsentVersion < AppLinks.legalConsentVersion && !Self.skipsLaunchMotion
    }

    /// The splash holds just long enough for the orb to register, then
    /// crossfades into the first screen. UI-test launches skip both the splash
    /// and the root crossfade, except `--ui-testing-splash`, which holds the
    /// splash still so the UI suite can capture it. That fixture skips splash
    /// motion too, so its capture shows the settled orb.
    private static let holdsSplashForCapture = ProcessInfo.processInfo.arguments.contains("--ui-testing-splash")
    private static let splashMinimum: TimeInterval = holdsSplashForCapture ? 8 : 1.2
    private static let skipsLaunchMotion = ProcessInfo.processInfo.arguments.contains {
        $0.hasPrefix("--ui-testing")
    }

    init() {
        _splashVisible = State(initialValue: !Self.skipsLaunchMotion || Self.holdsSplashForCapture)
    }

    var body: some View {
        ZStack {
            DS.Color.background.ignoresSafeArea()
            if isRestoring {
                Color.clear
            } else {
                destination
                    .transition(.opacity)
            }
            if needsLegalConsent {
                LegalConsentGateView(accepted: Binding(
                    get: { legalConsentVersion >= AppLinks.legalConsentVersion },
                    set: { if $0 { legalConsentVersion = AppLinks.legalConsentVersion } }))
                    .transition(.opacity)
            }
            if splashVisible {
                WildCircuitsLaunchView(animated: !Self.skipsLaunchMotion)
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .animation(reduceMotion || Self.skipsLaunchMotion ? nil : .easeInOut(duration: 0.28), value: stage)
        .task { await dismissSplash() }
    }

    private var isRestoring: Bool {
        if case .checking = auth.authState { true } else { false }
    }

    /// A stable key for the root screen, so a sign-in, email verification or
    /// workspace load crossfades instead of snapping. It stays constant while
    /// a sheet or form changes state on the same screen.
    private var stage: String {
        switch auth.authState {
        case .checking: "checking"
        case .signedOut: "signedOut"
        case .signingIn: "signingIn"
        case .error: "error"
        case .verifyEmail: "verifyEmail"
        case .membership: "membership"
        case .signedIn(let user):
            "signedIn:" + user.id + ":" + (auth.team?.id ?? "none")
        }
    }

    @ViewBuilder private var destination: some View {
        switch auth.authState {
        case .checking:
            EmptyView()
        case .signedOut, .signingIn, .error:
            AuthenticationView()
        case .verifyEmail(let address):
            VerifyEmailView(address: address)
        case .membership:
            MembershipView()
        case .signedIn(let user):
            if let team = auth.team, let workspace = auth.workspace {
                if workspace.recordsReady {
                    MainTabView(team: team, scope: user.id + ":" + team.id, packetFolder: workspace.privateFolder)
                        .modelContainer(workspace.container)
                        .environment(\.teamWorkspace, workspace)
                        .id(user.id + ":" + team.id)
                } else {
                    VStack(spacing: DS.Spacing.lg) {
                        if let error = workspace.syncError {
                            DataNotice(title: "Workspace unavailable", detail: error,
                                       icon: "arrow.trianglehead.clockwise", retry: workspace.reconnect)
                        } else {
                            ProgressView("Loading \(team.name)")
                        }
                        Button("Team Access", action: auth.switchTeam)
                        Button("Sign Out", action: auth.signOut)
                    }
                    .padding()
                }
            } else {
                #if DEBUG
                if let team = auth.team {
                    PreviewWorkspace(team: team)
                        .modelContainer(PreviewSupport.fixtureContainer)
                }
                #endif
            }
        }
    }

    /// Wait for the session check, then hold the obsidian orb until the
    /// minimum splash time has passed and crossfade into the app.
    private func dismissSplash() async {
        guard splashVisible else { return }
        while isRestoring && !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(30))
        }
        let remaining = Self.splashMinimum - Date().timeIntervalSince(splashStart)
        if remaining > 0 {
            try? await Task.sleep(for: .seconds(remaining))
        }
        guard !Task.isCancelled, splashVisible else { return }
        withAnimation(reduceMotion ? .linear(duration: 0.05) : .easeInOut(duration: 0.6)) {
            splashVisible = false
        }
    }
}

@MainActor
struct MainTabView: View {
    let team: TeamAccess
    @Environment(AuthenticationViewModel.self) private var auth
    @Environment(\.teamWorkspace) private var shared
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedTab: Tab = .today
    @State private var competition: CompetitionWorkspace
    @State private var scoutSection = ScoutTabView.ScoutSection.matches
    @State private var teamsFilter = TeamsTabView.Filter.search
    @State private var hubPath: [HubArea] = []
    @State private var previewWatchlist = SavedTeamsStore()

    init(team: TeamAccess, scope: String, packetFolder: URL? = nil, competition: CompetitionWorkspace? = nil) {
        self.team = team
        _competition = State(initialValue: competition ?? CompetitionWorkspace(teamNumber: team.number, scope: scope, packetFolder: packetFolder))
    }

    enum Tab: Hashable {
        case today, competition, scout, teams, hub, work, pit, assignments, savedTeams
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            TodayTabView(openTab: open)
                .tabItem { Label("Home", systemImage: "house") }
                .tag(Tab.today)
            CompetitionTabView()
                .tabItem { Label("Events", systemImage: "flag.checkered") }
                .tag(Tab.competition)
            ScoutTabView(section: $scoutSection)
                .tabItem { Label("Scout", systemImage: "binoculars") }
                .tag(Tab.scout)
            TeamsTabView(filter: $teamsFilter)
                .tabItem { Label("Teams", systemImage: "person.2") }
                .tag(Tab.teams)
            NavigationStack(path: $hubPath) {
                TeamTabView()
                    .navigationDestination(for: HubArea.self) { area in
                        switch area {
                        case .work: WorkTabView()
                        case .pit: PitTabView()
                        }
                    }
            }
            .tabItem { Label("Hub", systemImage: "square.grid.2x2") }
            .tag(Tab.hub)
        }
        .environment(competition)
        .environment(\.savedTeams, shared?.watchlist ?? previewWatchlist)
        .safeAreaInset(edge: .top, spacing: 0) {
            if let warning = auth.localCleanupWarning {
                HStack(alignment: .top, spacing: DS.Spacing.sm) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Device cleanup needs attention")
                            .font(.subheadline.weight(.semibold))
                        Text(warning)
                            .font(.footnote)
                            .foregroundStyle(DS.Color.detail)
                    }
                    Spacer(minLength: 0)
                    Button("Dismiss") { auth.dismissLocalCleanupWarning() }
                        .font(.footnote.weight(.semibold))
                }
                .padding(DS.Spacing.md)
                .background(DS.Color.surface)
            }
        }
        .task(id: competition.season) { await competition.loadEvents() }
        .task(id: competition.selected?.id) { await competition.loadSelected() }
        .onChange(of: shared?.activeSeason, initial: true) { previous, current in
            if let current, competition.season == (previous ?? 2026) || (previous == current && competition.season == 2026) {
                competition.season = current
            }
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            shared?.resumePendingWrites()
            Task { await competition.refreshIfStale() }
        }
    }

    private func open(_ tab: Tab) {
        switch tab {
        case .work: hubPath = [.work]; selectedTab = .hub
        case .pit: hubPath = [.pit]; selectedTab = .hub
        case .assignments: scoutSection = .assignments; selectedTab = .scout
        case .savedTeams: teamsFilter = .saved; selectedTab = .teams
        case .scout: scoutSection = .matches; selectedTab = .scout
        default: selectedTab = tab
        }
    }
}

enum HubArea: Hashable { case work, pit }
