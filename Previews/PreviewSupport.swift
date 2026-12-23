import SwiftUI
import SwiftData

@MainActor
enum PreviewSupport {
    static let container: ModelContainer = {
        let schema = WorkspaceStore.current
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        return try! ModelContainer(for: schema, configurations: [config])
    }()
}

#Preview("Sign In") {
    AuthenticationView()
        .environment(AuthenticationViewModel())
}

#Preview("Today") {
    TodayTabView(openTab: { _ in })
        .modelContainer(PreviewSupport.container)
        .environment(AuthenticationViewModel())
        .environment(CompetitionWorkspace())
}
#if DEBUG
extension PreviewSupport {
    static let fixtureContainer: ModelContainer = {
        let schema = WorkspaceStore.current
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        let container = try! ModelContainer(for: schema, configurations: [config])
        let db = container.mainContext
        db.insert(TaskItem(title: "Verify the intake after the spacer change", assignedToID: "fixture-member",
                           status: "inProgress", priority: "high", deadline: .now, tags: ["Intake"]))
        db.insert(TaskItem(title: "Pack the spare controller", assignedToID: "fixture-member",
                           priority: "medium", tags: ["Drive team"]))
        db.insert(TaskItem(title: "Review autonomous starts", status: "done", tags: ["Software"]))
        db.insert(InventoryItem(name: "M3 locknuts", quantity: 2, lowStockThreshold: 6, location: "Pit case A"))
        db.insert(InventoryItem(name: "Servo extensions", quantity: 14, location: "Electrical drawer"))
        db.insert(ScoutAssignment(remoteIdentity: "2026:FIXTURE:12:1234:fixture-member",
                                   author: "fixture-member", team: 1234, matchKey: "2026:FIXTURE:12",
                                   matchLabel: "Qualification 12", eventCode: "FIXTURE", scheduled: nil))
        try! db.save()
        return container
    }()
}

struct PreviewWorkspace: View {
    let team: TeamAccess
    @State private var competition = CompetitionWorkspace()
    private let event: FTCEvent
    private let example: FTCMatch

    init(team: TeamAccess) {
        self.team = team
        // Keep the fixture match in the future so Home and Match Day Brief show
        // a real scheduled start time instead of "Time pending" in captures.
        let zone = TimeZone(identifier: "America/New_York") ?? .current
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let today = calendar.startOfDay(for: .now)
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) ?? today
        let dayParts = calendar.dateComponents([.year, .month, .day], from: tomorrow)
        let day = String(format: "%04d-%02d-%02d", dayParts.year ?? 2026, dayParts.month ?? 1, dayParts.day ?? 1)
        var startParts = dayParts
        startParts.hour = 16
        startParts.minute = 30
        let start = calendar.date(from: startParts) ?? tomorrow
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = zone
        event = FTCEvent(season: 2026, code: "FIXTURE", name: "Southern League Meet",
            start: day, end: day, timezone: "America/New_York", location: nil, modifiedRules: false)
        example = FTCMatch(eventSeason: 2026, eventCode: "FIXTURE", id: 12, hasBeenPlayed: false,
            scheduledStartTime: formatter.string(from: start), actualStartTime: nil, tournamentLevel: "Quals", series: nil,
            scores: nil, teams: [
                .init(teamNumber: 36611, alliance: "Red", station: "One", onField: true,
                      noShow: false, dq: false, surrogate: false),
                .init(teamNumber: 1234, alliance: "Red", station: "Two", onField: true,
                      noShow: false, dq: false, surrogate: false),
                .init(teamNumber: 5678, alliance: "Blue", station: "One", onField: true,
                      noShow: false, dq: false, surrogate: false),
            ])
    }

    var body: some View {
        switch ProcessInfo.processInfo.arguments.last(where: { $0.hasPrefix("--screen=") }) {
        case "--screen=chat":
            NavigationStack { transcript }
        case "--screen=profile":
            NavigationStack {
                TeamProfileView(number: 36611, event: event, directory: TeamDirectory(names: [36611: "Wild Circuits"]),
                                stats: .init(rank: 2, qualMatchesPlayed: 5, wins: 4, losses: 1, ties: 0,
                                             opr: .init(totalPoints: 30.4, totalPointsNp: 24.7, autoPoints: 6.1)),
                                matches: [example], useLiveProvider: false)
            }
            .environment(competition)
        case "--screen=scouting":
            MatchReportStart(target: ScoutTarget(match: example, team: 36611))
        default:
            MainTabView(team: team, scope: "ui-testing", competition: competition)
                .onAppear {
                    competition.setFixture(event: event, matches: [example],
                                           names: [36611: "Wild Circuits", 1234: "Riverbots", 5678: "Northside Nerds"])
                }
        }
    }

    private var transcript: some View {
        let reference = Date(timeIntervalSince1970: 1_794_764_400)
        let messages = [
            WorkspaceMessage(id: "fixture-1", sender: "morgan", text: "Queue opens in ten minutes. Bring the spare controller and meet at the pit table.",
                             link: nil, date: reference),
            WorkspaceMessage(id: "fixture-2", sender: "taylor", text: "I’ll bring it. The checklist is ready for review.",
                             link: nil, date: reference.addingTimeInterval(60)),
            WorkspaceMessage(id: "fixture-3", sender: "morgan", text: "Thanks. We’ll verify the intake before heading over.",
                             link: nil, date: reference.addingTimeInterval(120))
        ]
        return ScrollView {
            LazyVStack(spacing: DS.Spacing.md) {
                ForEach(messages) { message in
                    ConversationBubble(message: message,
                                       name: message.sender == "taylor" ? "You" : "Morgan Lee",
                                       mine: message.sender == "taylor")
                }
            }
            .padding(DS.Spacing.lg)
        }
        .navigationTitle("Team Chat")
        .navigationBarTitleDisplayMode(.inline)
    }
}
#endif
