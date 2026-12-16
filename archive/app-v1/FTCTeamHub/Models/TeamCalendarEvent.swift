import Foundation
import SwiftData

/// Official team season events (league meets, practice, tournament).
@Model
final class TeamCalendarEvent {
    @Attribute(.unique) var id: UUID
    var title: String
    var venue: String
    var address: String
    var startDate: Date
    var endDate: Date
    var notes: String
    var isChampionship: Bool
    var sortOrder: Int

    init(
        id: UUID = UUID(),
        title: String,
        venue: String,
        address: String,
        startDate: Date,
        endDate: Date,
        notes: String = "",
        isChampionship: Bool = false,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.title = title
        self.venue = venue
        self.address = address
        self.startDate = startDate
        self.endDate = endDate
        self.notes = notes
        self.isChampionship = isChampionship
        self.sortOrder = sortOrder
    }

    var mapsURL: URL? {
        let q = [venue, address].filter { !$0.isEmpty }.joined(separator: ", ")
        var components = URLComponents(string: "https://maps.apple.com/")
        components?.queryItems = [URLQueryItem(name: "q", value: q)]
        return components?.url
    }

    var daysUntil: Int {
        Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: .now), to: Calendar.current.startOfDay(for: startDate)).day ?? 0
    }

    var isPast: Bool { endDate < .now }

    var isToday: Bool {
        Calendar.current.isDateInToday(startDate) || (startDate <= .now && endDate >= .now)
    }
}

enum SeasonCalendarSeeder {
    /// Seeds the team NJ league schedule if the calendar is empty.
    @MainActor
    static func seedIfNeeded(context: ModelContext) {
        let descriptor = FetchDescriptor<TeamCalendarEvent>()
        guard let count = try? context.fetchCount(descriptor), count == 0 else { return }

        let cal = Calendar.current
        func day(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int) -> Date {
            var c = DateComponents()
            c.year = year; c.month = month; c.day = day; c.hour = hour; c.minute = minute
            return cal.date(from: c) ?? .now
        }

        // Schedule as provided by the team (practice through league tournament).
        let events: [TeamCalendarEvent] = [
            TeamCalendarEvent(
                title: "Practice Event",
                venue: "Rowan University",
                address: "Rowan University, Glassboro, NJ",
                startDate: day(2026, 10, 10, 8, 30),
                endDate: day(2026, 10, 10, 15, 0),
                notes: "Practice event — does not impact league standings. Attendance is important.",
                isChampionship: false,
                sortOrder: 0
            ),
            TeamCalendarEvent(
                title: "1st League Meet",
                venue: "Holmdel High School",
                address: "36 Crawfords Corner Rd, Holmdel, NJ 07733",
                startDate: day(2026, 10, 24, 8, 30),
                endDate: day(2026, 10, 24, 16, 30),
                notes: "First official league meet. Plan travel and robot transport early.",
                sortOrder: 1
            ),
            TeamCalendarEvent(
                title: "2nd League Meet",
                venue: "Williamstown Middle School",
                address: "561 Clayton Rd, Williamstown, NJ",
                startDate: day(2026, 11, 15, 8, 30),
                endDate: day(2026, 11, 15, 16, 30),
                notes: "Second league meet. Bring scouting notes and spare batteries.",
                sortOrder: 2
            ),
            TeamCalendarEvent(
                title: "3rd League Meet",
                venue: "Howell High School",
                address: "405 Squankum Yellowbrook Rd, Farmingdale, NJ",
                startDate: day(2027, 1, 23, 8, 30),
                endDate: day(2027, 1, 23, 16, 30),
                notes: "Third league meet. Final chance to tune before the tournament.",
                sortOrder: 3
            ),
            TeamCalendarEvent(
                title: "League Tournament",
                venue: "North Burlington County Middle School",
                address: "160 Mansfield Rd East, Columbus, NJ 08022",
                startDate: day(2027, 2, 27, 8, 30),
                endDate: day(2027, 2, 27, 16, 30),
                notes: "League Tournament 🏆 — full-day competition. Arrive early for inspection.",
                isChampionship: true,
                sortOrder: 4
            )
        ]

        for e in events { context.insert(e) }
        try? context.save()
    }
}
