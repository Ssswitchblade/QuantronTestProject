//
//  TaskDetailsViewController.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import UIKit

final class TaskDetailsViewController: UIViewController {

    var presenter: TaskDetailsViewOutputProtocol!
    var imageProcessingService: ImageProcessingServiceProtocol!
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let nameTextField = UITextField()
    private let imageView = UIImageView()
    private let selectImageButton = UIButton(type: .system)
    private let completedSwitch = UISwitch()
    private let completedLabel = UILabel()
    private let deleteButton = UIButton(type: .system)
    private let saveButton = UIButton(type: .system)
    
    private var selectedImage: UIImage?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        presenter.viewDidLoad()
    }
    
    private func setupUI() {
        title = "Task Details"
        view.backgroundColor = .systemBackground
        
        // Setup scroll view
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        // Setup name text field
        nameTextField.placeholder = "Enter task name"
        nameTextField.borderStyle = .roundedRect
        nameTextField.font = .preferredFont(forTextStyle: .body)
        nameTextField.translatesAutoresizingMaskIntoConstraints = false
        nameTextField.delegate = self
        
        // Setup image view
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 12
        imageView.backgroundColor = .systemGray6
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        // Setup select image button
        selectImageButton.setTitle("Change Image", for: .normal)
        selectImageButton.backgroundColor = .systemBlue
        selectImageButton.setTitleColor(.white, for: .normal)
        selectImageButton.layer.cornerRadius = 8
        selectImageButton.addTarget(self, action: #selector(selectImageTapped), for: .touchUpInside)
        selectImageButton.translatesAutoresizingMaskIntoConstraints = false
        
        // Setup completed switch and label
        completedLabel.text = "Task Completed"
        completedLabel.font = .preferredFont(forTextStyle: .headline)
        completedLabel.translatesAutoresizingMaskIntoConstraints = false
        
        completedSwitch.addTarget(self, action: #selector(completedSwitchChanged), for: .valueChanged)
        completedSwitch.translatesAutoresizingMaskIntoConstraints = false
        
        // Setup save button
        saveButton.setTitle("Save Changes", for: .normal)
        saveButton.backgroundColor = .systemGreen
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.layer.cornerRadius = 8
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        
        // Setup delete button
        deleteButton.setTitle("Delete Task", for: .normal)
        deleteButton.backgroundColor = .systemRed
        deleteButton.setTitleColor(.white, for: .normal)
        deleteButton.layer.cornerRadius = 8
        deleteButton.addTarget(self, action: #selector(deleteButtonTapped), for: .touchUpInside)
        deleteButton.translatesAutoresizingMaskIntoConstraints = false
        
        // Add subviews
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(nameTextField)
        contentView.addSubview(imageView)
        contentView.addSubview(selectImageButton)
        contentView.addSubview(completedLabel)
        contentView.addSubview(completedSwitch)
        contentView.addSubview(saveButton)
        contentView.addSubview(deleteButton)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Scroll view
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Content view
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Name text field
            nameTextField.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            nameTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            nameTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            nameTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // Image view
            imageView.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 20),
            imageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 200),
            imageView.heightAnchor.constraint(equalToConstant: 200),
            
            // Select image button
            selectImageButton.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 16),
            selectImageButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            selectImageButton.widthAnchor.constraint(equalToConstant: 140),
            selectImageButton.heightAnchor.constraint(equalToConstant: 44),
            
            // Completed label
            completedLabel.topAnchor.constraint(equalTo: selectImageButton.bottomAnchor, constant: 30),
            completedLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            
            // Completed switch
            completedSwitch.centerYAnchor.constraint(equalTo: completedLabel.centerYAnchor),
            completedSwitch.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            // Save button
            saveButton.topAnchor.constraint(equalTo: completedLabel.bottomAnchor, constant: 30),
            saveButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            saveButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            saveButton.heightAnchor.constraint(equalToConstant: 50),
            
            // Delete button
            deleteButton.topAnchor.constraint(equalTo: saveButton.bottomAnchor, constant: 16),
            deleteButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            deleteButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            deleteButton.heightAnchor.constraint(equalToConstant: 50),
            deleteButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    @objc private func selectImageTapped() {
        let imagePicker = UIImagePickerController()
        imagePicker.delegate = self
        imagePicker.sourceType = .photoLibrary
        imagePicker.allowsEditing = true
        present(imagePicker, animated: true)
    }
    
    @objc private func completedSwitchChanged() {
        presenter.didChangeCompletedStatus(completedSwitch.isOn)
    }
    
    @objc private func saveButtonTapped() {
        setButtonsEnabled(false)
        presenter.didTapSaveButton()
    }
    
    @objc private func deleteButtonTapped() {
        setButtonsEnabled(false)
        presenter.didTapDeleteButton()
    }
    
    private func setButtonsEnabled(_ enabled: Bool) {
        saveButton.isEnabled = enabled
        deleteButton.isEnabled = enabled
        selectImageButton.isEnabled = enabled
        nameTextField.isEnabled = enabled
        completedSwitch.isEnabled = enabled
        
        saveButton.alpha = enabled ? 1.0 : 0.5
        deleteButton.alpha = enabled ? 1.0 : 0.5
        selectImageButton.alpha = enabled ? 1.0 : 0.5
    }
}

//MARK: TaskDetailsViewInputProtocol
extension TaskDetailsViewController: TaskDetailsViewInputProtocol {
    func configureWithTask(name: String, image: UIImage?, isCompleted: Bool) {
        nameTextField.text = name
        completedSwitch.isOn = isCompleted
        
        // Load image asynchronously if available
        if let image = image {
            imageView.image = image
        } else {
            imageView.image = UIImage(systemName: "photo")
            imageView.tintColor = .systemGray3
        }
    }
    
    func showDeleteConfirmation(completion: @escaping () -> Void) {
        let alert = UIAlertController(title: "Delete Task", message: "Are you sure you want to delete this task?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { _ in
            completion()
        })
        present(alert, animated: true)
    }
    
    func showAlert(title: String, message: String) {
        setButtonsEnabled(true)
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    func showAlert(title: String, message: String, with complition: @escaping () -> Void) {
        setButtonsEnabled(true)
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) {_ in
            complition()
        })

        present(alert, animated: true)
    }
}

//MARK: UIImagePickerControllerDelegate
extension TaskDetailsViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let editedImage = info[.editedImage] as? UIImage {
            selectedImage = editedImage
        } else if let originalImage = info[.originalImage] as? UIImage {
            selectedImage = originalImage
        }
        
        if let image = selectedImage {
            imageView.image = image
            presenter.didChangeImage(image)
        }
        
        picker.dismiss(animated: true)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}

//MARK: UITextFieldDelegate
extension TaskDetailsViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let newText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string)
        presenter.didChangeTaskName(newText)
        return true
    }
}
