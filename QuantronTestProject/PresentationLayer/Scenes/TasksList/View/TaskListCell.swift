//
//  TaskListCell.swift
//  QuantronTestProject
//
//  Created by Assistant on 19.10.2025.
//  Updated by Kiro on 24.10.2025.
//

import UIKit

final class TaskListCell: UITableViewCell {
    static let reuseId = "TaskListCell"
    
    // MARK: - Properties
    
    private let titleLabel = UILabel()
    private let statusLabel = UILabel()
    private let dateLabel = UILabel()
    private let taskImageView = UIImageView()
    private let stack = UIStackView()
    private let contentStack = UIStackView()
    
    // Image loading
    private var currentImageKey: String?
    private var imageProcessingService: ImageProcessingServiceProtocol?
    
    // MARK: - Initialization
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setUp()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUp()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        // Cancel any pending image loading
        currentImageKey = nil
        taskImageView.image = nil
    }
    
    // MARK: - Setup
    
    private func setUp() {
        selectionStyle = .none
        
        titleLabel.font = .preferredFont(forTextStyle: .headline)
        statusLabel.font = .preferredFont(forTextStyle: .subheadline)
        statusLabel.textColor = .secondaryLabel
        dateLabel.font = .preferredFont(forTextStyle: .footnote)
        dateLabel.textColor = .tertiaryLabel
        
        taskImageView.contentMode = .scaleAspectFill
        taskImageView.clipsToBounds = true
        taskImageView.layer.cornerRadius = 8
        taskImageView.backgroundColor = .systemGray6
        taskImageView.translatesAutoresizingMaskIntoConstraints = false
        
        stack.axis = .vertical
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(statusLabel)
        stack.addArrangedSubview(dateLabel)
        
        contentStack.axis = .horizontal
        contentStack.spacing = 12
        contentStack.alignment = .top
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentStack.addArrangedSubview(stack)
        contentStack.addArrangedSubview(taskImageView)
        
        contentView.addSubview(contentStack)
        
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            contentStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            
            taskImageView.widthAnchor.constraint(equalToConstant: 60),
            taskImageView.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    func configure(with vm: TaskModel, imageService: ImageProcessingServiceProtocol) {
        self.imageProcessingService = imageService
        
        titleLabel.text = vm.name
        statusLabel.text = vm.completed ? "✓ Done" : "○ Pending"
        statusLabel.textColor = vm.completed ? .systemGreen : .secondaryLabel
        dateLabel.text = vm.date

        loadImage(base64: vm.photoBase64)
    }
    
    private func loadImage(base64: String?) {
        guard let photoBase64 = base64, !photoBase64.isEmpty else {
            setPlaceholderImage()
            return
        }
        
        currentImageKey = photoBase64
        
        imageProcessingService?.convertFromBase64(photoBase64) { [weak self] image in
            guard
                let self,
                self.currentImageKey == photoBase64
            else {
                return
            }
            
            if let image = image {
                self.taskImageView.image = image
            } else {
                self.setPlaceholderImage()
            }
        }
    }
    
    private func setPlaceholderImage() {
        taskImageView.image = UIImage(systemName: "photo")
        taskImageView.tintColor = .systemGray3
    }
}
