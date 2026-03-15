//
//  NetworkService.swift
//  NumberRush
//
//  Created by Zhanserik Aldibay on 15.03.2026.
//

import Foundation
import Combine

class NetworkService {
    private let url = URL(string: "https://69b5deb5583f543fbd9c87eb.mockapi.io/wins")!
    
    func fetchWins() -> AnyPublisher<[WinRecord], Error> {
        URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: [WinRecord].self, decoder: JSONDecoder())
            .mapError { $0 as Error }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func saveWin(name: String, timeMs: Int) -> AnyPublisher<WinRecord, Error> {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let newRecord = WinRecord(id: nil, name: name, timeMs: timeMs)
        request.httpBody = try? JSONEncoder().encode(newRecord)
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .map(\.data)
            .decode(type: WinRecord.self, decoder: JSONDecoder())
            .mapError { $0 as Error }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func deleteWin(id: String) -> AnyPublisher<Void, Error> {
        let deleteURL = url.appendingPathComponent(id)
        var request = URLRequest(url: deleteURL)
        request.httpMethod = "DELETE"
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .map { _ in () }
            .mapError { $0 as Error }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}
