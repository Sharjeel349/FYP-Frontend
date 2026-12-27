//
//  ParentService.swift
//  FYP
//
//  Created by Adeel Ahmed  on 27/12/2026.
//

import Foundation

class ParentService {
    static let shared = ParentService()
    private let network = NetworkManager()
    
    func fetchProfile(parentId: Int) async throws -> [ParentModel] {
        // Calling your GET endpoint
        let data = try await network.request(url: "/parent/\(parentId)/dashboard", method: "GET")
        
        // Decode the data into your struct
        let profile = try JSONDecoder().decode([ParentModel].self, from: data)
        return profile
    }
    

    func fetchSemesters(parentId: Int, studentId: String) async throws -> [ChildSemester] {
        let data = try await network.request(url: "/parent/\(parentId)/children/\(studentId)/semesters", method: "GET")
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode([ChildSemester].self, from: data)
    }

    func fetchMessages(parentId: Int, studentId: String) async throws -> [ChildMessage] {
        let data = try await network.request(url: "/parent/\(parentId)/children/\(studentId)/messages", method: "GET")
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode([ChildMessage].self, from: data)
    }
}
