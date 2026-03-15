//
//  GameViewModel.swift
//  NumberRush
//
//  Created by Zhanserik Aldibay on 15.03.2026.
//

import Foundation
import Combine

class GameViewModel {
    @Published var timeString = "00.00"
    @Published var nextTarget = 1
    @Published var isGameActive = false
    @Published var isFinished = false
    @Published var numbers: [Int] = []
    
    private var startTime: Date?
    private var secondsPassed: Double = 0.0
    private var timerCancellable: AnyCancellable?
    private var cancellables = Set<AnyCancellable>()
    
    func startGame() {
        resetGame()
        numbers = (1...9).shuffled()
        isGameActive = true
        startTime = Date()
        
        timerCancellable = Timer.publish(every: 0.01, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateTimer()
            }
    }
    
    private func updateTimer() {
        secondsPassed += 0.01
        timeString = String(format: "%.2f", secondsPassed)
    }
    
    func resetGame() {
        timerCancellable?.cancel()
        secondsPassed = 0.0
        timeString = "00.00"
        nextTarget = 1
        isGameActive = false
        isFinished = false
    }
    
    func checkNumber(_ number: Int) {
        if number == nextTarget {
            nextTarget += 1
            if nextTarget > 9 {
                finishGame()
            }
        }
    }
    
    private func finishGame() {
        timerCancellable?.cancel()
        isGameActive = false
        isFinished = true
    }
}
