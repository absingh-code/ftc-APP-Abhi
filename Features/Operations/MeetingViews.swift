import SwiftUI
import SwiftData

// MARK: - Meetings

struct MeetingsView: View {
    @Environment(\.teamWorkspace) private var shared
    @Query(sort: \TeamMeeting.date, order: .reverse) private var meetings: [TeamMeeting]
    @State private var adding = false
    @State private var editing: TeamMeeting?

    private var canCoordinate: Bool { shared?.team.canCoordinate ?? false }
    private var upcoming: [TeamMeeting] {
        meetings.filter(\.isUpcoming).sorted { $0.date < $1.date }
    }
    private var past: [TeamMeeting] {
        meetings.filter { !$0.isUpcoming }.sorted { $0.date > $1.date }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.xxl) {
                ConsolePageHeader(eyebrow: "Team minutes", title: "Meetings",
                                  detail: "Agenda, decisions and who was in the room.") {
                    ConsoleStatus(title: "\(meetings.count) records", tone: DS.Color.muted)
                }
                if let next = upcoming.first {
                    nextMeetingPanel(next)
                }
                if meetings.isEmpty {
                    ContentUnavailableView("No meetings yet",
                                           systemImage: "person.3",
                                           description: Text("Record an agenda before the meeting and the decisions after it. Attendance is voluntary and only stored in this workspace."))
                }
                if !upcoming.isEmpty {
                    section("Upcoming", rows: upcoming)
                }
                if !past.isEmpty {
                    section("Past", rows: past)
                }
                Text(canCoordinate
                     ? "Minutes are coordinator-written records. Attendance is a simple team check-in; the app does not track location or rank participation."
                     : "You can read the minutes and attendance. An administrator or mentor edits the record.")
                    .font(.caption)
                    .foregroundStyle(DS.Color.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, DS.Spacing.xl)
            .padding(.top, DS.Spacing.lg)
            .padding(.bottom, DS.Spacing.xxl)
        }
        .background(DS.Color.canvas)
        .navigationTitle("Meetings")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("New meeting", systemImage: "plus") { adding = true }
                    .disabled(!canCoordinate)
            }
        }
        .sheet(isPresented: $adding) { NavigationStack { MeetingEditor() } }
        .sheet(item: $editing) { meeting in NavigationStack { MeetingEditor(meeting: meeting) } }
    }

    private func nextMeetingPanel(_ meeting: TeamMeeting) -> some View {
        Button {
            editing = meeting
        } label: {
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                ConsoleEyebrow(text: "Next meeting")
                Text(meeting.title)
                    .font(.system(.largeTitle, design: .default).weight(.bold))
                    .fontWidth(.compressed)
                    .foregroundStyle(DS.Color.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.65)
                Text(meeting.date.formatted(date: .complete, time: .shortened))
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(DS.Color.muted)
                if !meeting.agenda.trimmed.isEmpty {
                    Text(meeting.agenda)
                        .font(.footnote)
                        .foregroundStyle(DS.Color.muted)
                        .lineLimit(3)
                }
            }
            .padding(DS.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(DS.Color.surface)
            .overlay(alignment: .leading) {
                Rectangle().fill(DS.Color.signal).frame(width: 3)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func section(_ title: String, rows: [TeamMeeting]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ConsoleRule()
            Text(title)
                .font(.headline)
                .foregroundStyle(DS.Color.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.vertical, DS.Spacing.sm)
            ForEach(rows) { meeting in
                Button {
                    editing = meeting
                } label: {
                    HStack(alignment: .top, spacing: DS.Spacing.lg) {
                        VStack(spacing: 0) {
                            Text(meeting.date.formatted(.dateTime.month(.abbreviated)).uppercased())
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(DS.Color.muted)
                            Text(meeting.date.formatted(.dateTime.day()))
                                .font(.title2.weight(.bold).monospacedDigit())
                                .foregroundStyle(DS.Color.ink)
                        }
                        .frame(width: 40)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(meeting.title)
                                .font(.body.weight(.medium))
                                .foregroundStyle(DS.Color.ink)
                            Text(meeting.date.formatted(date: .omitted, time: .shortened)
                                 + (meeting.facilitator.trimmed.isEmpty ? "" : " · \(meeting.facilitator)"))
                                .font(.caption)
                                .foregroundStyle(DS.Color.muted)
                            Text(meeting.attendance.isEmpty
                                 ? "Attendance not recorded"
                                 : "\(meeting.attendance.count) attended")
                                .font(.caption2)
                                .foregroundStyle(DS.Color.muted)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(DS.Color.muted.opacity(0.7))
                            .accessibilityHidden(true)
                    }
                    .padding(.vertical, DS.Spacing.md)
                    .frame(minHeight: DS.Control.minimum)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                ConsoleRule()
            }
        }
    }
}

// MARK: - Meeting editor

struct MeetingEditor: View {
    var meeting: TeamMeeting?
    @Environment(\.modelContext) private var context
    @Environment(\.teamWorkspace) private var shared
    @Environment(\.dismiss) private var dismiss
    @Environment(AuthenticationViewModel.self) private var auth

    @State private var title = ""
    @State private var date = Date.now
    @State private var facilitator = ""
    @State private var agenda = ""
    @State private var notes = ""
    @State private var decisions = ""
    @State private var attendance: Set<String> = []
    @State private var error: String?
    @State private var confirmingDelete = false
    @State private var taskNote: String?

    private var canCoordinate: Bool { shared?.team.canCoordinate ?? false }
    private var canEdit: Bool { canCoordinate && shared?.team.canEdit != false }
    private var members: [AppUser] {
        (shared?.members ?? []).sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    var body: some View {
        Form {
            Section("Meeting") {
                TextField("Title", text: $title)
                    .disabled(!canEdit)
                DatePicker("Date and time", selection: $date)
                    .disabled(!canEdit)
                TextField("Facilitator", text: $facilitator)
                    .disabled(!canEdit)
            }
            Section("Agenda") {
                TextField("What will the team decide or review?", text: $agenda, axis: .vertical)
                    .lineLimit(3...8)
                    .disabled(!canEdit)
            }
            Section("Minutes") {
                TextField("What happened?", text: $notes, axis: .vertical)
                    .lineLimit(3...10)
                    .disabled(!canEdit)
                TextField("Decisions and owners", text: $decisions, axis: .vertical)
                    .lineLimit(2...8)
                    .disabled(!canEdit)
            }
            Section("Attendance") {
                if members.isEmpty {
                    Text("Roster unavailable.").foregroundStyle(.secondary)
                }
                ForEach(members) { member in
                    Toggle(isOn: binding(for: member)) {
                        VStack(alignment: .leading, spacing: 1) {
                            Text(member.name)
                            Text(TeamRoles.title(member.role)).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    .disabled(!canEdit)
                }
                Text("A simple check-in, not a location record. Leave everyone off if the team prefers not to track attendance.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            if meeting != nil, shared?.team.canEdit == true {
                Section("Follow-up") {
                    Button("Create follow-up task", systemImage: "checklist") { createTask() }
                    if let taskNote {
                        Text(taskNote).font(.footnote).foregroundStyle(DS.Color.muted)
                    }
                }
            }
            FormSaveError(message: error)
            if meeting != nil, canEdit {
                Section {
                    Button("Delete meeting", role: .destructive) { confirmingDelete = true }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(DS.Color.canvas)
        .navigationTitle(meeting == nil ? "New Meeting" : "Meeting")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(canEdit ? "Cancel" : "Done") { dismiss() }
            }
            if canEdit {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(title.trimmed.isEmpty)
                }
            }
        }
        .onAppear(perform: populate)
        .confirmationDialog("Delete this meeting?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive, action: delete)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The minutes and attendance for this meeting are removed. Follow-up tasks already created are kept.")
        }
    }

    private func binding(for member: AppUser) -> Binding<Bool> {
        Binding(get: { attendance.contains(member.id) },
                set: { value in
                    if value { attendance.insert(member.id) } else { attendance.remove(member.id) }
                })
    }

    private func populate() {
        guard let meeting else {
            date = .now
            facilitator = auth.currentUser?.name ?? ""
            return
        }
        title = meeting.title
        date = meeting.date
        facilitator = meeting.facilitator
        agenda = meeting.agenda
        notes = meeting.notes
        decisions = meeting.decisions
        attendance = Set(meeting.attendance)
    }

    private func save() {
        guard canEdit else { return }
        let row = meeting ?? TeamMeeting(title: title.trimmed)
        if meeting == nil { context.insert(row) }
        row.title = title.trimmed
        row.date = date
        row.facilitator = facilitator.trimmed
        row.agenda = agenda.trimmed
        row.notes = notes.trimmed
        row.decisions = decisions.trimmed
        row.attendance = attendance.sorted()
        row.updatedAt = .now
        do {
            try saveWorkspace(context, in: shared)
            dismiss()
        } catch {
            context.rollback()
            self.error = "Couldn’t save these minutes. Your text is still here."
        }
    }

    private func createTask() {
        guard let meeting, let user = auth.currentUser else { return }
        let task = TaskItem(title: "Follow up: \(meeting.title)",
                            assignedToID: user.id,
                            status: "todo",
                            priority: "medium",
                            tags: ["Meeting follow-up"])
        context.insert(task)
        do {
            try saveWorkspace(context, in: shared)
            taskNote = "Task added to Work."
        } catch {
            context.rollback()
            self.error = "Couldn’t create the follow-up task."
        }
    }

    private func delete() {
        guard let meeting else { return }
        context.delete(meeting)
        do {
            try saveWorkspace(context, in: shared)
            dismiss()
        } catch {
            context.rollback()
            self.error = "Couldn’t delete this meeting. Try again."
        }
    }
}
