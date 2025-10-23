//
//  TasksListViewController.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import UIKit

final class TaskListViewController: UIViewController {

    var presenter: TaskListViewOutputProtocol!
    var imageProcessingService: ImageProcessingServiceProtocol!
    
    private var dataSource: UITableViewDiffableDataSource<Int, TaskModel>!
    
    private let tableView: UITableView = {
        let v = UITableView(frame: .zero, style: .plain)
        v.translatesAutoresizingMaskIntoConstraints = false
        v.tableFooterView = UIView()
        return v
    }()
    
    private let addButton: UIButton = {
        let b = UIButton(type: .system)
        b.translatesAutoresizingMaskIntoConstraints = false
        b.backgroundColor = .systemBlue
        b.tintColor = .white
        b.setImage(UIImage(systemName: "plus"), for: .normal)
        b.layer.cornerRadius = 28
        b.layer.masksToBounds = true
        return b
    }()
    
    private let refreshControl = UIRefreshControl()
    
    private let emptyStateView = EmptyStateView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Tasks"
        view.backgroundColor = .systemBackground
        setupTable()
        setupEmptyState()
        setupAddButton()
        setupRefreshControl()
        presenter.viewDidLoad()
    }
    
    private func setupTable() {
        view.addSubview(tableView)
        tableView.delegate = self
        tableView.register(TaskListCell.self, forCellReuseIdentifier: TaskListCell.reuseId)

        dataSource = UITableViewDiffableDataSource<Int, TaskModel>(
            tableView: tableView
        ) { [weak self] tableView, indexPath, item in
            guard let self = self else { return UITableViewCell() }
            let cell = tableView.dequeueReusableCell(withIdentifier: TaskListCell.reuseId, for: indexPath) as! TaskListCell
            cell.configure(with: item, imageService: self.imageProcessingService)
            return cell
        }
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupEmptyState() {
        emptyStateView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyStateView)
        NSLayoutConstraint.activate([
            emptyStateView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emptyStateView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupRefreshControl() {
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }
    
    @objc private func handleRefresh() {
        presenter.viewDidLoad()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.refreshControl.endRefreshing()
        }
    }
    
    private func setupAddButton() {
        view.addSubview(addButton)
        addButton.addTarget(self, action: #selector(didTapAdd), for: .touchUpInside)
        NSLayoutConstraint.activate([
            addButton.widthAnchor.constraint(equalToConstant: 56),
            addButton.heightAnchor.constraint(equalToConstant: 56),
            addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20)
        ])
    }
    
    @objc private func didTapAdd() {
        presenter.didTapAddTask()
    }
}

//MARK: TaskListViewInputProtocol
extension TaskListViewController: TaskListViewInputProtocol {
    func showTasks(_ tasks: [TaskModel]) {
        refreshControl.endRefreshing()
        
        // Show/hide empty state
        emptyStateView.isHidden = !tasks.isEmpty
        tableView.isHidden = tasks.isEmpty
        
        var snapshot = NSDiffableDataSourceSnapshot<Int, TaskModel>()
        snapshot.appendSections([0])
        snapshot.appendItems(tasks, toSection: 0)
        dataSource.apply(snapshot, animatingDifferences: true)
    }

    func showAlert(title: String, message: String) {
        refreshControl.endRefreshing()
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

//MARK: UITableViewDelegate
extension TaskListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let taskModel = dataSource.itemIdentifier(for: indexPath) else { return }
        presenter.didSelectTask(with: taskModel.id)
    }
}
