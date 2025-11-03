// The Swift Programming Language
// https://docs.swift.org/swift-book

import Foundation
import Alamofire // Diperlukan untuk ekstensi URLConvertible

// Semua definisi di Infrastructure Shared harus PUBLIC
// agar dapat diakses oleh package lain (e.g., Category, SearchView).

// MARK: - API Base URL
public struct API {
    // URL, bukan String
    public static let baseURL = URL(string: "https://www.themealdb.com/api/json/v1/1/")!
}

// MARK: - Endpoint Protocol
public protocol EndPoint {
    var url: URL { get }
}

// MARK: - Endpoint Definitions
public enum EndPoints {

    // Builder seragam (harus public)
    public static func build(path: String, query: [URLQueryItem] = []) -> URL {
        // pakai isDirectory: false
        let url = API.baseURL.appendingPathComponent(path, isDirectory: false)
        var comps = URLComponents(url: url, resolvingAgainstBaseURL: false)!
        comps.queryItems = query.isEmpty ? nil : query
        return comps.url!
    }

    // MARK: - GET
    public enum Gets: EndPoint { // Enum harus public
        case categories
        case meals(category: String?)
        case meal(id: String?)
        case search(query: String?)
        case random

        public var url: URL { // Properti harus public
            switch self {
            case .categories:
                return EndPoints.build(path: "categories.php")

            case .meals(let c):
                return EndPoints.build(
                    path: "filter.php",
                    query: c.map { [URLQueryItem(name: "c", value: $0)] } ?? []
                )

            case .meal(let id):
                return EndPoints.build(
                    path: "lookup.php",
                    query: id.map { [URLQueryItem(name: "i", value: $0)] } ?? []
                )

            case .search(let q):
                return EndPoints.build(
                    path: "search.php",
                    query: q.map { [URLQueryItem(name: "s", value: $0)] } ?? []
                )
            case .random:
                return EndPoints.build(path: "random.php")
            }
        }
    }

    // MARK: - POST
    public enum Post: EndPoint { // Enum harus public
        case addFavorite(mealId: String, userId: String)
        case createMeal(name: String, category: String)

        public var url: URL { // Properti harus public
            switch self {
            case .addFavorite(let mealId, let userId):
                return EndPoints.build(
                    path: "addFavorite.php",
                    query: [
                        URLQueryItem(name: "mealID", value: mealId),
                        URLQueryItem(name: "userID", value: userId)
                    ]
                )
            case .createMeal(let name, let category):
                return EndPoints.build(
                    path: "createMeal.php",
                    query: [
                        URLQueryItem(name: "name", value: name),
                        URLQueryItem(name: "category", value: category)
                    ]
                )
            }
        }
    }
}

// MARK: - Alamofire Extension (Public)
// Ekstensi ini harus public agar package lain dapat memanggil AF.request(endpoint)
extension EndPoints.Gets: URLConvertible {
    public func asURL() throws -> URL { url }
}

extension EndPoints.Post: URLConvertible {
    public func asURL() throws -> URL { url }
}
