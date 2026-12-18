import SwiftUI
#if os(iOS)
import UIKit
#endif

@main
struct BenchmarksApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ConverterView()
            }
            .tint(Color(red: 0.13, green: 0.54, blue: 0.46))
        }
    }
}

struct ConverterView: View {
    @AppStorage("category") private var selected = Category.length
    @AppStorage("places") private var places = 4
    @AppStorage("denominator") private var denominator = 16
    @AppStorage("hiddenUnits") private var hidden = Category.allCases.flatMap {
        $0.units.dropFirst($0.defaultCount).map(\.id)
    }.joined(separator: "|")

    @State private var settings = false
    @State private var entries: [Category: Entry] = [:]
    @FocusState private var focused: String?

    private struct Entry {
        let unit: Measure
        let text: String
        var base: Double? { unit.parse(text) }
    }

    private var entry: Entry? { entries[selected] }
    private var excluded: Set<String> { Set(hidden.components(separatedBy: "|")) }
    private var visible: [Measure] { selected.units.filter { !excluded.contains($0.id) } }

    private func value(for unit: Measure) -> Binding<String> {
        Binding {
            if entry?.unit == unit { return entry?.text ?? "" }
            guard let base = entry?.base else { return "" }
            return unit.display(base, places: places, denominator: denominator)
        } set: { text in
            entries[selected] = Entry(unit: unit, text: text)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Picker("Measurement", selection: $selected) {
                ForEach(Category.allCases) { category in
                    Text(category.rawValue).tag(category)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.bottom, 12)
            .onChange(of: selected) { _, _ in focused = nil }

            List {
                Section {
                    ForEach(visible) { unit in
                        row(unit)
                    }
                } header: {
                    Text("Enter a value in any row").textCase(nil)
                } footer: {
                    if let entry, !entry.text.isEmpty && entry.base == nil {
                        Text(hint(entry.unit)).foregroundStyle(.red)
                    } else if selected == .volume {
                        Text("US customary liquid measures")
                    } else if selected == .length {
                        Text("Fractional inches rounded to the nearest 1/\(denominator) inch")
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .navigationTitle("Units")
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button("Clear", systemImage: "arrow.counterclockwise") {
                    entries[selected] = nil
                }
                .disabled(entry == nil)
                Button("Units and precision", systemImage: "slider.horizontal.3") {
                    focused = nil
                    settings = true
                }
            }
            #if os(iOS)
            ToolbarItemGroup(placement: .keyboard) {
                if let unit = visible.first(where: { $0.id == focused }) {
                    Button("±") {
                        let field = value(for: unit)
                        let text = field.wrappedValue
                        field.wrappedValue = text.hasPrefix("-") ? String(text.dropFirst()) : "-" + text
                    }
                    .accessibilityLabel("Change sign")
                }
                Spacer()
                Button("Done") { focused = nil }
            }
            #endif
        }
        .sheet(isPresented: $settings) { preferences }
    }

    private func hint(_ unit: Measure) -> String {
        switch unit.style {
        case .feet: return "Enter feet and inches, for example 5' 6 1/2\"."
        case .fraction: return "Enter a decimal or fraction, for example 3 1/2."
        case .decimal: return "Enter a number with one decimal separator and no grouping."
        }
    }

    private func row(_ unit: Measure) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text(unit.name).font(.subheadline.weight(.semibold))
                Spacer()
                if entry?.unit == unit {
                    Text("Input").font(.caption.weight(.semibold)).foregroundStyle(.orange)
                }
            }
            HStack(alignment: .firstTextBaseline) {
                TextField(unit.style == .feet ? "5' 6 1/2\"" : unit.style == .fraction ? "3 1/2" : "0",
                          text: value(for: unit))
                    .font(.title2.monospacedDigit())
                    .textFieldStyle(.plain)
                    .focused($focused, equals: unit.id)
                    .accessibilityLabel(unit.name)
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .keyboardType(unit.style == .decimal ? .decimalPad : .numbersAndPunctuation)
                    #endif
                Text(unit.symbol).font(.callout).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onTapGesture { focused = unit.id }
        .contextMenu {
            Button("Copy value", systemImage: "doc.on.doc") {
                #if os(iOS)
                UIPasteboard.general.string = value(for: unit).wrappedValue
                #endif
            }
            .disabled(entry?.base == nil)
        }
    }

    private var preferences: some View {
        NavigationStack {
            Form {
                Section("Precision") {
                    Stepper("Decimal places: \(places)", value: $places, in: 0...6)
                    if selected == .length {
                        Picker("Nearest inch fraction", selection: $denominator) {
                            ForEach([2, 4, 8, 16, 32, 64], id: \.self) { d in
                                Text("1/\(d)").tag(d)
                            }
                        }
                    }
                }
                Section("Displayed units") {
                    ForEach(selected.units) { unit in
                        Toggle(unit.name, isOn: Binding {
                            !excluded.contains(unit.id)
                        } set: { enabled in
                            var updated = excluded
                            if enabled { updated.remove(unit.id) }
                            else { updated.insert(unit.id) }
                            hidden = updated.sorted().joined(separator: "|")
                            if entry?.base == nil { entries[selected] = nil }
                        })
                        .disabled(visible.count <= 2 && visible.contains(unit))
                    }
                    Button("Restore default units") {
                        var updated = excluded.subtracting(selected.units.map(\.id))
                        updated.formUnion(selected.units.dropFirst(selected.defaultCount).map(\.id))
                        hidden = updated.sorted().joined(separator: "|")
                        if entry?.base == nil { entries[selected] = nil }
                    }
                }
            }
            .navigationTitle(selected.rawValue)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { settings = false }
                }
            }
        }
    }
}
