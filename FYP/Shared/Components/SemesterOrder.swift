extension String {
    var semesterCalendarOrder: Int? {
        let parts = lowercased().split { !$0.isLetter && !$0.isNumber }
        let seasons = ["winter": 0, "spring": 1, "summer": 2, "fall": 3, "autumn": 3]
        guard let year = parts.first(where: { $0.count == 4 && Int($0) != nil }).flatMap({ Int($0) }),
              let season = parts.compactMap({ seasons[String($0)] }).first else { return nil }
        return year * 4 + season
    }
}
