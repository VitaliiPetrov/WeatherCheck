import Foundation

enum NoteDateFormatters {
    private static let listTime: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        f.locale = .current
        return f
    }()

    private static let detailTime: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .full
        f.timeStyle = .medium
        f.locale = .current
        return f
    }()

    private static let forecastCell: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEE, MMM d, HH:mm"
        f.locale = .current
        return f
    }()

    static func listString(from date: Date) -> String {
        listTime.string(from: date)
    }

    static func detailString(from date: Date) -> String {
        detailTime.string(from: date)
    }

    static func forecastString(from date: Date) -> String {
        forecastCell.string(from: date)
    }
}
