//
//  LeaderboardViewController.swift
//  NumberRush
//
//  Created by Zhanserik Aldibay on 15.03.2026.
//

import UIKit
import Combine

class LeaderboardViewController: UIViewController {
    
    private let tableView = UITableView()
    private let viewModel = LeaderboardViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        viewModel.fetchTopRecords()
    }
    
    private func setupUI() {
        title = "Leaderboard"
        view.backgroundColor = .systemBackground
        
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.dataSource = self
        tableView.frame = view.bounds
        view.addSubview(tableView)
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Clear All",
            style: .plain,
            target: self,
            action: #selector(clearTapped)
        )
    }
    
    private func setupBindings() {
        viewModel.$records
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
    }
    
    @objc private func clearTapped() {
        viewModel.clearAllRecords()
    }
}

extension LeaderboardViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.records.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        let record = viewModel.records[indexPath.row]
        
        let seconds = Double(record.timeMs) / 1000.0
        cell.textLabel?.text = "#\(indexPath.row + 1)  \(record.name) - \(String(format: "%.2f", seconds))s"
        return cell
    }
}
