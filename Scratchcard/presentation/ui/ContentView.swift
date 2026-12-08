//
//  ContentView.swift
//  Scratchcard
//
//  Created by Michal Ondrejo on 08.12.2026.
//

import SwiftUI

struct ContentView: View {

    private enum ActionLayout {
        static let rowSpacing: CGFloat = 10
        static let itemSpacing: CGFloat = 14
        static let rowPadding: CGFloat = 14
        static let rowCornerRadius: CGFloat = 18
        static let iconSize: CGFloat = 40
        static let iconCornerRadius: CGFloat = 12
        static let iconBackgroundOpacity = 0.12
    }

    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @State private var viewModel: ScratchCardViewModel

    var body: some View {
        let layout = ScratchCardLayout.summaryLayout(verticalSizeClass: verticalSizeClass)

        NavigationStack {
            layout {
                ScratchCardArtwork(state: viewModel.state)

                VStack(spacing: ActionLayout.rowSpacing) {
                    NavigationLink {
                        ScratchView(viewModel: viewModel)
                    } label: {
                        actionLabel(Localization.localize(Localization.scratchCard), icon: "sparkles")
                    }

                    NavigationLink {
                        ActivationView(viewModel: viewModel)
                    } label: {
                        actionLabel(Localization.localize(Localization.activateCode), icon: "checkmark.shield")
                    }
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: ScratchCardLayout.maxContentWidth)
            .padding(ScratchCardLayout.screenPadding)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .navigationTitle(Localization.localize(Localization.scratchCard))
            .background(Color(uiColor: .systemGroupedBackground))
        }
        .alert(Localization.localize(Localization.activationFailed), isPresented: $viewModel.showsActivationError) {
            Button(Localization.localize(Localization.confirm), role: .cancel) {}
        } message: {
            Text(Localization.localize(Localization.activationFailedMessage))
        }
    }

    init(viewModel: ScratchCardViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private func actionLabel(_ title: String, icon: String) -> some View {
        HStack(spacing: ActionLayout.itemSpacing) {
            Image(systemName: icon)
                .font(.body.weight(.semibold))
                .foregroundStyle(Color.accentColor)
                .frame(width: ActionLayout.iconSize, height: ActionLayout.iconSize)
                .background(
                    Color.accentColor.opacity(ActionLayout.iconBackgroundOpacity),
                    in: RoundedRectangle(cornerRadius: ActionLayout.iconCornerRadius)
                )
                .accessibilityHidden(true)

            Text(title)
                .font(.body.weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.forward")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
        }
        .padding(ActionLayout.rowPadding)
        .background(
            Color(uiColor: .secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: ActionLayout.rowCornerRadius)
        )
        .contentShape(RoundedRectangle(cornerRadius: ActionLayout.rowCornerRadius))
    }
}

#Preview {
    ContentView(viewModel: ScratchcardApp.makeViewModel())
}
