// SwiftUI: builds this file's views and layout.
import SwiftUI

// Screen: onboarding dates; tap a field to pick birth and device activation month and year, then Continue or Skip.
struct ChildProfileView: View {
    @State private var vm: ChildProfileViewModel

    init(vm: ChildProfileViewModel) {
        _vm = State(initialValue: vm)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                EchoGrassStage(size: 128, characterScale: 1.077, characterTop: -0.115) {
                    EchoAssetImage(name: "img_leo_cupcake")
                }
                .padding(.top, 110)

                Text("About your child")
                    .echoFont(.heading, .bold)
                    .foregroundStyle(EchoColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 18)

                Text("These dates help us pick the right practice.")
                    .echoFont(.supporting)
                    .foregroundStyle(EchoColor.textSecondary)
                    .padding(.top, EchoSpacing.xs)

                form
                    .padding(.top, 33)
                    .padding(.horizontal, 13)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, EchoSpacing.screenHorizontal)
            .padding(.bottom, EchoSpacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .echoScreenBackground()
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden()
        .sheet(item: $vm.editingField) { _ in
            calendarSheet
        }
    }

    private var form: some View {
        VStack(spacing: 18.5) {
            DateFieldRow(title: "Date of birth", value: vm.text(for: .dateOfBirth),
                         placeholder: vm.placeholder(for: .dateOfBirth)) {
                vm.didTapField(.dateOfBirth)
            }
            DateFieldRow(title: "Aid or implant activation date", value: vm.text(for: .activationDate),
                         placeholder: vm.placeholder(for: .activationDate)) {
                vm.didTapField(.activationDate)
            }

            Button("Continue", action: vm.didTapContinue)
                .buttonStyle(.echoPrimary)

            Button(action: vm.didTapSkip) {
                Text("Skip for now")
                    .echoFont(.body)
                    .foregroundStyle(EchoColor.accent)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.plain)
            .padding(.top, -12)
        }
        .padding(.horizontal, 23.5)
        .padding(.top, 21.5)
        .padding(.bottom, 20)
        .echoCard()
    }

    private var calendarSheet: some View {
        NavigationStack {
            Group {
                if vm.isMonthYearOnly {
                    monthYearPicker
                } else {
                    DatePicker(vm.editingTitle, selection: $vm.draftDate, in: vm.draftRange, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                }
            }
                .padding(.horizontal, EchoSpacing.l)
                .navigationTitle(vm.editingTitle)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Clear", action: vm.didClearDate)
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done", action: vm.didConfirmDate)
                    }
                }
        }
        .presentationDetents([vm.isMonthYearOnly ? .height(320) : .height(480)])
    }

    private var monthYearPicker: some View {
        let cal = Calendar.current
        let month = cal.component(.month, from: vm.draftDate)
        let year = cal.component(.year, from: vm.draftDate)
        return HStack(spacing: 0) {
            Picker("Month", selection: Binding(get: { month }, set: { vm.setDraft(month: $0, year: year) })) {
                ForEach(1...12, id: \.self) { m in
                    Text(cal.monthSymbols[m - 1]).tag(m)
                }
            }
            Picker("Year", selection: Binding(get: { year }, set: { vm.setDraft(month: month, year: $0) })) {
                ForEach(vm.draftYears, id: \.self) { y in
                    Text(String(y)).tag(y)
                }
            }
        }
        .pickerStyle(.wheel)
    }
}

// One tappable date field showing the chosen month and year or a placeholder.
private struct DateFieldRow: View {
    let title: String
    let value: String?
    var placeholder = "mm/dd/yyyy"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: EchoSpacing.xs) {
                HStack(spacing: 6) {
                    Text(title)
                        .echoFont(.supporting, .semibold)
                        .foregroundStyle(EchoColor.textPrimary)
                    Image(systemName: "calendar")
                        .font(.system(size: 18))
                        .foregroundStyle(EchoColor.accent)
                }
                Text(value ?? placeholder)
                    .echoFont(.body)
                    .foregroundStyle(value == nil ? EchoColor.fieldPlaceholder : EchoColor.textPrimary)
                    .frame(height: 27)
                Rectangle()
                    .fill(EchoColor.fieldUnderline)
                    .frame(height: 0.8)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(value ?? "Not set")
        .accessibilityHint(placeholder == "mm/yyyy" ? "Opens month and year" : "Opens a calendar")
    }
}

#Preview {
    let container = AppContainer.dummy(startPastOnboarding: false)
    return NavigationStack {
        ChildProfileView(vm: container.makeChildProfileViewModel())
    }
    .environment(container)
    .environment(container.router)
}
