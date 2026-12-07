//
//  ModeBoard.swift
//  GeoDeducr
//
//  Created by stud on 17/11/2026.
//

import Foundation
import SwiftUI

/// The wooden board with the five mode cards.
struct ModeBoard: View {
    /// The mode the player tapped. HomeView owns it (@State); the board only changes it (@Binding).
    @Binding var selectedMode: GameMode?

    // The last finished Daily Challenge, saved by ProgressService.
    @AppStorage(StorageKey.dailyDay) private var dailyDay = 0
    @AppStorage(StorageKey.dailyScore) private var dailyScore = 0

    var body: some View {
        VStack(spacing: 10) {
            Text("Choose a mode")
                .font(.gdTitle2)
                .foregroundStyle(Color.textOnBoard)
                .shadow(color: .outline, radius: 0, y: 2)
                .accessibilityAddTraits(.isHeader)

            // Redraws the cards every minute, so the Daily card opens again when a new day starts.
            TimelineView(.everyMinute) { timeline in
                VStack(spacing: 10) {
                    ForEach(GameMode.allCases) { mode in
                        card(for: mode, now: timeline.date)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 20)
        .chunkyBackground(fill: .surfaceBoard, lip: .outline, cornerRadius: 28, lipHeight: 8)
        .overlay { nails }
    }

    /// Something the player taps is a Button (HIG), with our card as its label.
    private func card(for mode: GameMode, now: Date) -> some View {
        let isDoneToday = mode == .daily && dailyDay == DailyChallenge.dayNumber(for: now)
        return Button {
            selectedMode = mode
        } label: {
            ModeCard(
                title: mode.title,
                subtitle: isDoneToday ? doneSubtitle(now: now) : mode.subtitle,
                icon: isDoneToday ? "checkmark.circle.fill" : mode.icon,
                fill: mode.fill,
                lip: mode.lip,
                textColor: mode.textColor
            )
        }
        .buttonStyle(.plain)   // keep our own look instead of the default blue button style
        .disabled(isDoneToday)
    }

    /// Design: after today's Daily Challenge its card shows the score and the time to the next one.
    private func doneSubtitle(now: Date) -> String {
        "\(dailyScore.formatted()) pts · next in \(DailyChallenge.hoursUntilNext(from: now)) h"
    }

    /// Four nails, one in each corner of the board.
    private var nails: some View {
        VStack {
            HStack { nail; Spacer(); nail }
            Spacer()
            HStack { nail; Spacer(); nail }
        }
        .padding(10)
        .accessibilityHidden(true)   // decoration only
    }

    private var nail: some View {
        Circle()
            .fill(Color.surfaceLip)
            .stroke(Color.outline, lineWidth: 2)
            .frame(width: 10, height: 10)
    }
}

#Preview {
    ModeBoard(selectedMode: .constant(nil))   // a fixed value, only for the preview
        .padding()
}
