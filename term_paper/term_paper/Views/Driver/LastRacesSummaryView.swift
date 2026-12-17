import SwiftUI

struct LastRacesSummaryView: View {
    let stats: [RaceStats]

    var body: some View {
        if stats.isEmpty {
            Text("Ще немає завершених гонок")
                .foregroundStyle(Theme.secondaryText)
        } else {
            ForEach(stats) { stat in
                VStack(alignment: .leading, spacing: 4) {
                    Text(stat.weekend.meeting.meetingName)
                        .font(.headline)
                    if let result = stat.result {
                        HStack {
                            Text(result.statusText)
                                .bold()
                                .foregroundStyle(Theme.accent)
                            if let gap = result.gapText {
                                Text(gap).foregroundStyle(Theme.secondaryText)
                            }
                        }
                    } else {
                        Text("Не брав участі").foregroundStyle(Theme.secondaryText)
                    }
                }
            }
        }
    }
}
