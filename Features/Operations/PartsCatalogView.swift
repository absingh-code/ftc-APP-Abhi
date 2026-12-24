import SwiftUI

/// Searchable picker for the built-in FTC parts catalog. Finance, Procurement
/// and the Part Plan open it so a teammate can choose a real vendor part
/// instead of typing a part name and number from memory.
struct PartsCatalogPicker: View {
    @Environment(\.dismiss) private var dismiss
    let onSelect: (CatalogPart) -> Void
    @State private var query = ""
    @State private var vendor: String?

    private var results: [CatalogPart] {
        PartsCatalog.search(query, vendor: vendor)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Vendor", selection: $vendor) {
                        Text("All vendors").tag(nil as String?)
                        ForEach(PartsCatalog.vendors, id: \.self) { name in
                            Text(name).tag(Optional(name))
                        }
                    }
                    .pickerStyle(.menu)
                } footer: {
                    Text("Prices are USD list-price estimates. Check the vendor before you order. You can change any field after you pick a part, and you can still type a part by hand.")
                }
                if results.isEmpty {
                    ContentUnavailableView("No matching parts",
                                           systemImage: "magnifyingglass",
                                           description: Text("Search by part name, part number or vendor, or close this list and type the part by hand."))
                }
                ForEach(PartsCatalog.vendors, id: \.self) { name in
                    catalogSection(name)
                }
            }
            .listStyle(.insetGrouped)
            .searchable(text: $query, prompt: "Search parts or part numbers")
            .navigationTitle("Parts Catalog")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    @ViewBuilder
    private func catalogSection(_ name: String) -> some View {
        let items = results.filter { $0.vendor == name }
        if !items.isEmpty {
            Section(name) {
                ForEach(items) { part in
                    Button {
                        onSelect(part)
                        dismiss()
                    } label: {
                        HStack(alignment: .top, spacing: DS.Spacing.md) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(part.name)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(DS.Color.ink)
                                    .multilineTextAlignment(.leading)
                                Text(part.detail)
                                    .font(.caption)
                                    .foregroundStyle(DS.Color.muted)
                            }
                            Spacer(minLength: DS.Spacing.sm)
                            Text(OperationsMath.money(part.estimatedCents))
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(DS.Color.ink)
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(part.name), \(part.vendor), \(OperationsMath.money(part.estimatedCents))")
                }
            }
        }
    }
}
