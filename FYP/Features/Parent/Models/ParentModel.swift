//
//  ParentModel.swift
//  FYP
//
//  Created by Adeel Ahmed  on 27/12/2026.
//

import Foundation

struct ParentModel: Codable ,Identifiable{
    let registrationNo: String 
    let name: String
    let cgpa: Double?
    let semester: Int
    var id: String { registrationNo }
//    let sectionCode: String
//    let advisorName: String
//    let advisorDesignation: String
    // Maps your Python snake_case to Swift camelCase
    enum CodingKeys: String, CodingKey {
        case name
        case registrationNo = "sid"
        case cgpa
        case semester
    }
}


struct ChildMessage: Decodable, Identifiable {
    let messageId: Int
    let messageText: String
    let isStressed: Bool
    var id: Int { messageId }
}

struct ChildSemester: Decodable {
    let termId: Int
    let name: String
    let average: Double?
}
