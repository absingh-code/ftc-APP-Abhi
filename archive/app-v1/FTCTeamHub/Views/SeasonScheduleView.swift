import SwiftUI
import SwiftData

struct SeasonScheduleView: View {
    @Query(sort: \TeamCalendarEvent.sortOrder) private var events: [TeamCalendarEvent]

    var body: some View {
        List {
            Section {
                Text("Save these dates. Attendance and participation matter — plan travel early.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .listRowBackground(Color.clear)
            }

            ForEach(events) { event in
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(event.title)
                                .font(.headline)
                            if event.isChampionship {
                                Text("🏆")
                            }
                            Spacer()
                            statusChip(for: event)
                        }

                        Label(event.startDate.formatted(date: .complete, time: .omitted), systemImage: "calendar")
                            .font(.subheadline)
                        Label(
                            "\(event.startDate.formatted(date: .omitted, time: .shortened)) – \(event.endDate.formatted(date: .omitted, time: .shortened))",
                            systemImage: "clock"
                        )
                        .font(.subheadline)

                        Label(event.venue, systemImage: "mappin.and.ellipse")
                            .font(.subheadline)
                        if !event.address.isEmpty {
                            Text(event.address)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        if !event.notes.isEmpty {
                            Text(event.notes)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .padding(.top, 2)
                        }

                        if let url = event.mapsURL {
                            Link(destination: url) {
                                Label("Open in Maps", systemImage: "map")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .padding(.top, 4)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("Season Schedule")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func statusChip(for event: TeamCalendarEvent) -> some View {
        if event.isToday {
            Text("TODAY")
                .font(.caption2.bold())
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.green.opacity(0.2), in: Capsule())
                .foregroundStyle(.green)
        } else if event.isPast {
            Text("Done")
                .font(.caption2.weight(.medium))
                .foregroundStyle(.secondary)
        } else {
            Text(event.daysUntil == 0 ? "Tomorrow" : "In \(event.daysUntil)d")
                .font(.caption2.bold())
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.accentColor.opacity(0.15), in: Capsule())
                .foregroundStyle(Color.accentColor)
        }
    }
}

#Preview {
    NavigationStack {
        SeasonScheduleView()
    }
    .modelContainer(makePreviewContainer())
}
