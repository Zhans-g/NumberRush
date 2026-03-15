//
//  LeaderboardViewModel.swift
//  NumberRush
//
//  Created by Zhanserik Aldibay on 15.03.2026.
//

import Foundation
import Combine

class LeaderboardViewModel {
    @Published var records: [WinRecord] = []
    @Published var isLoading = false
    
    private let networkService = NetworkService()
    private var cancellables = Set<AnyCancellable>()
    
    func fetchTopRecords() {
        isLoading = true
        networkService.fetchWins()
            .map { wins in
                wins.sorted { $0.timeMs < $1.timeMs }
                    .prefix(10)
                    .map { $0 }
            }
            .replaceError(with: [])
            .receive(on: DispatchQueue.main)
            .sink { [weak self] sortedWins in
                self?.records = sortedWins
                self?.isLoading = false
            }
            .store(in: &cancellables)
    }
    
    func clearAllRecords() {
        isLoading = true
        networkService.fetchWins()
            .flatMap { records in
                Publishers.Sequence(sequence: records.map { self.networkService.deleteWin(id: $0.id ?? "") })
                    .flatMap { $0 }
                    .collect()
            }
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { _ in
                self.fetchTopRecords()
            }, receiveValue: { _ in })
            .store(in: &cancellables)
    }
}
