import SwiftUI

struct MeetingRowView: View {
    let weekend: RaceWeekend
    var isNext = false

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            flag

            VStack(alignment: .leading, spacing: 4) {
                if let style = badgeStyle {
                    StatusBadge(style: style)
                }
                Text(weekend.meeting.meetingName)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("\(weekend.meeting.circuitShortName), \(weekend.meeting.countryName)")
                    .font(.subheadline)
                    .foregroundStyle(Theme.secondaryText)
                Label(raceStartText, systemImage: "flag.checkered")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                Text("Час на трасі: \(raceTimeAtTrack)")
                    .font(.caption2)
                    .foregroundStyle(Theme.secondaryText)
            }

            Spacer(minLength: 8)

            NotificationButton(weekend: weekend)
        }
        .cardStyle()
    }

    private var flag: some View {
        AsyncImage(url: weekend.meeting.countryFlag) { image in
            image.resizable().scaledToFit()
        } placeholder: {
            Color.white.opacity(0.08)
        }
        .frame(width: 44, height: 28)
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.white.opacity(0.2), lineWidth: 0.5))
    }

    private var badgeStyle: StatusBadge.Style? {
        if weekend.race.dateEnd < Date() { return .finished }
        return isNext ? .next : nil
    }

    /// Час старту в часовому поясі пристрою
    private var raceStartText: String {
        weekend.race.dateStart.formatted(
            .dateTime.day().month(.abbreviated).hour().minute()
                .locale(Locale(identifier: "uk_UA"))
        )
    }

    /// Час старту за місцевим часом траси.
    private var raceTimeAtTrack: String {
        var style = Date.FormatStyle(date: .omitted, time: .shortened)
        style.timeZone = weekend.race.trackTimeZone
        return weekend.race.dateStart.formatted(style)
    }
}
