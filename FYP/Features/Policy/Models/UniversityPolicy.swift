import Foundation

struct UniversityPolicy: Decodable, Identifiable, Equatable {
    var id = ""
    var revision = 0
    var title = ""
    var content = ""
    var romanUrdu = ""

    var isNew: Bool { id.isEmpty }

    var isValid: Bool {
        let spaces = CharacterSet.whitespacesAndNewlines
        return !title.trimmingCharacters(in: spaces).isEmpty
            && !content.trimmingCharacters(in: spaces).isEmpty
            && title.unicodeScalars.count <= 120
            && content.unicodeScalars.count <= 1500
            && romanUrdu.unicodeScalars.count <= 1500
    }
}
