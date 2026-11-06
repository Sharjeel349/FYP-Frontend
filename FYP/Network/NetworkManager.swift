//
//  NetworkManager.swift
//  FYP
//
//  Created by Sharjeel Ahmed on 31/03/2026.
//

import Foundation
import Combine

class NetworkManager {
    static let defaultBaseURL = "http://192.168.0.107:8000/api"
    static let baseURLKey = "server_base_url"

    /// Reads/writes base URL from/to UserDefaults
    static var baseURL: String {
        get {
            return UserDefaults.standard.string(forKey: baseURLKey) ?? defaultBaseURL
        }
        set {
            let formatted = formatBaseURL(newValue)
            UserDefaults.standard.set(formatted, forKey: baseURLKey)
        }
    }

    /// Automatically formats user input IP/URL to ensure http:// is prepended and /api is appended if missing
    static func formatBaseURL(_ input: String) -> String {
        var formatted = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if formatted.isEmpty {
            return defaultBaseURL
        }
        if !formatted.hasPrefix("http://") && !formatted.hasPrefix("https://") {
            formatted = "http://" + formatted
        }
        while formatted.hasSuffix("/") {
            formatted.removeLast()
        }
        if !formatted.hasSuffix("/api") && !formatted.contains("/api/") {
            formatted += "/api"
        }
        return formatted
    }

    /// Instance property that dynamically accesses the static base URL
    var baseURL: String {
        get {
            return NetworkManager.baseURL
        }
        set {
            NetworkManager.baseURL = newValue
        }
    }

    
    func request(url: String, method: String, body: [String: Any]? = nil) async throws -> Data {
        let cleanBase = baseURL.hasSuffix("/") ? String(baseURL.dropLast()) : baseURL
        let rawEndpoint = url.hasPrefix("/") ? url : "/" + url
        let cleanEndpoint: String
        if cleanBase.hasSuffix("/api") && rawEndpoint.hasPrefix("/api/") {
            cleanEndpoint = String(rawEndpoint.dropFirst(4))
        } else {
            cleanEndpoint = rawEndpoint
        }
        guard let fullurl = URL(string: cleanBase + cleanEndpoint) else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: fullurl)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Adding body data here for POST method call
        if let body = body {
                    request.httpBody = try JSONSerialization.data(withJSONObject: body)
                }
        
        //calling the API here
        let (data, response) = try await URLSession.shared.data(for: request)
        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            let errorData = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            let detail = errorData?["detail"] as? String ?? "Server error occurred"
            
            throw NSError(domain: "APIError", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: detail])
        }
        return data
        }
    
    
    private func makeUploadRequest(
        url: String,
        fileData: Data,
        fileName: String,
        mimeType: String,
        parameters: [String: String]?
    ) throws -> URLRequest {
        guard let fullurl = URL(string: baseURL + url) else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: fullurl)
        request.httpMethod = "POST"
        request.timeoutInterval = 180

        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue(
            "multipart/form-data; boundary=\(boundary)",
            forHTTPHeaderField: "Content-Type"
        )

        var body = Data()
        if let parameters = parameters {
            for (key, value) in parameters {
                body.append("--\(boundary)\r\n".data(using: .utf8)!)
                body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
                body.append("\(value)\r\n".data(using: .utf8)!)
            }
        }
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"audio_file\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
            body.append(fileData)
            body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body
        return request
    }

    func uploadFile(
        url: String,
        fileData: Data,
        fileName: String,
        mimeType: String = "audio/m4a",
        parameters: [String: String]? = nil
    ) async throws -> Data {
        let request = try makeUploadRequest(
            url: url,
            fileData: fileData,
            fileName: fileName,
            mimeType: mimeType,
            parameters: parameters
        )
        let (data, response) = try await URLSession.shared.data(for: request)

        if let httpResponse = response as? HTTPURLResponse,
           !(200...299).contains(httpResponse.statusCode) {
            let errorData = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            let detail = errorData?["detail"] as? String ?? "Server error occurred"
            throw NSError(
                domain: "APIError",
                code: httpResponse.statusCode,
                userInfo: [NSLocalizedDescriptionKey: detail]
            )
        }
        return data
    }

    func uploadFileStream(
        url: String,
        fileData: Data,
        fileName: String,
        mimeType: String = "audio/m4a",
        parameters: [String: String]? = nil
    ) async throws -> (URLSession.AsyncBytes, URLResponse) {
        let request = try makeUploadRequest(
            url: url,
            fileData: fileData,
            fileName: fileName,
            mimeType: mimeType,
            parameters: parameters
        )
        let (bytes, response) = try await URLSession.shared.bytes(for: request)
        if let httpResponse = response as? HTTPURLResponse,
           !(200...299).contains(httpResponse.statusCode) {
            throw NSError(
                domain: "APIError",
                code: httpResponse.statusCode,
                userInfo: [NSLocalizedDescriptionKey: "Server error occurred"]
            )
        }
        return (bytes, response)
    }
}
