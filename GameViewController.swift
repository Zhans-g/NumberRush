//
//  GameViewController.swift
//  NumberRush
//
//  Created by Zhanserik Aldibay on 15.03.2026.
//

import UIKit
import Combine

class GameViewController: UIViewController {
    
    private let viewModel = GameViewModel()
    private var cancellables = Set<AnyCancellable>()
    private var gridButtons: [UIButton] = []

    private let timeLabel = UILabel()
    private let nextLabel = UILabel()
    private let startButton = UIButton(type: .system)
    private let resetButton = UIButton(type: .system)
    private let gridStackView = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Number Rush"
        setupUI()
        setupConstraints()
        setupBindings()
    }

    private func setupUI() {
        timeLabel.text = "Time: 00.00"
        timeLabel.font = .monospacedDigitSystemFont(ofSize: 24, weight: .bold)
        
        nextLabel.text = "Next: 1"
        nextLabel.font = .systemFont(ofSize: 20)

        startButton.setTitle("Start", for: .normal)
        startButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        startButton.addTarget(self, action: #selector(startTapped), for: .touchUpInside)
        
        resetButton.setTitle("Reset", for: .normal)
        resetButton.setTitleColor(.systemRed, for: .normal)
        resetButton.addTarget(self, action: #selector(resetTapped), for: .touchUpInside)

        setupGrid()
    }

    private func setupGrid() {
        gridStackView.axis = .vertical
        gridStackView.distribution = .fillEqually
        gridStackView.spacing = 10

        for _ in 0..<3 {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.distribution = .fillEqually
            rowStack.spacing = 10
            
            for _ in 0..<3 {
                let btn = UIButton(type: .system)
                btn.backgroundColor = .systemBlue
                btn.setTitleColor(.white, for: .normal)
                btn.titleLabel?.font = .boldSystemFont(ofSize: 24)
                btn.layer.cornerRadius = 8
                btn.addTarget(self, action: #selector(numberTapped(_:)), for: .touchUpInside)
                btn.isEnabled = false
                gridButtons.append(btn)
                rowStack.addArrangedSubview(btn)
            }
            gridStackView.addArrangedSubview(rowStack)
        }
    }
    
    private func setupConstraints() {
        let views = [timeLabel, nextLabel, gridStackView, startButton, resetButton]
        views.forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }

        NSLayoutConstraint.activate([
            timeLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            timeLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            nextLabel.topAnchor.constraint(equalTo: timeLabel.bottomAnchor, constant: 10),
            nextLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            gridStackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            gridStackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            gridStackView.widthAnchor.constraint(equalToConstant: 300),
            gridStackView.heightAnchor.constraint(equalToConstant: 300),

            startButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50),
            startButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 50),
            startButton.widthAnchor.constraint(equalToConstant: 100),

            resetButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50),
            resetButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -50),
            resetButton.widthAnchor.constraint(equalToConstant: 100)
        ])
    }
    
    private func setupBindings() {
        viewModel.$timeString
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.timeLabel.text = "Time: \($0)" }
            .store(in: &cancellables)

        viewModel.$nextTarget
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.nextLabel.text = "Next: \($0)" }
            .store(in: &cancellables)

        viewModel.$numbers
            .receive(on: DispatchQueue.main)
            .sink { [weak self] nums in
                guard let self = self, nums.count == 9 else { return }
                for (index, num) in nums.enumerated() {
                    self.gridButtons[index].setTitle("\(num)", for: .normal)
                    self.gridButtons[index].isEnabled = true
                    self.gridButtons[index].alpha = 1.0
                }
            }
            .store(in: &cancellables)
            
        viewModel.$isFinished
            .filter { $0 == true }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.showWinAlert()
            }
            .store(in: &cancellables)
    }

    @objc private func startTapped() {
        viewModel.startGame()
    }

    @objc private func resetTapped() {
        viewModel.resetGame()
        gridButtons.forEach {
            $0.setTitle("", for: .normal)
            $0.isEnabled = false
            $0.alpha = 0.5
        }
    }

    @objc private func numberTapped(_ sender: UIButton) {
        guard let title = sender.currentTitle, let num = Int(title) else { return }
        viewModel.checkNumber(num)
    }
    
    private func showWinAlert() {
        let alert = UIAlertController(title: "You Win!", message: "Time: \(viewModel.timeString)s\nEnter your name:", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "Name (min 2 chars)"
        }
        
        let saveAction = UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            guard let name = alert.textFields?.first?.text, let self = self else { return }
            
            let trimmedName = name.trimmingCharacters(in: .whitespaces)
            if trimmedName.count >= 2 {
                self.saveResult(name: trimmedName)
            } else {
                print("Invalid name")
            }
        }
        
        alert.addAction(saveAction)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    private func saveResult(name: String) {
        let timeMs = Int((Double(viewModel.timeString) ?? 0) * 1000)
        
        let networkService = NetworkService()
        networkService.saveWin(name: name, timeMs: timeMs)
            .sink(receiveCompletion: { completion in
                if case .failure(let error) = completion {
                    print("Error saving: \(error)")
                }
            }, receiveValue: { record in
                print("Successfully saved: \(record.name)")
                self.showLeaderboard()
            })
            .store(in: &cancellables)
    }
    
    @objc private func showLeaderboard() {
        let leaderboardVC = LeaderboardViewController()
        navigationController?.pushViewController(leaderboardVC, animated: true)
    }
}
