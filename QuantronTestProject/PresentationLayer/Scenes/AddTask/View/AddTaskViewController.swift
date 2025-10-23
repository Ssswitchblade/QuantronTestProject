//
//  AddTaskViewController.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 19.10.2025.
//

import UIKit

final class AddTaskViewController: UIViewController {

    var presenter: AddTaskViewOutputProtocol!
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let nameTextField = UITextField()
    private let imageView = UIImageView()
    private let selectImageButton = UIButton(type: .system)
    private let createTaskButton = UIButton(type: .system)
    
    private var selectedImage: UIImage?

    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
    }
    
    private func setupUI() {
        title = "Add Task"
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
        selectImageButton.setTitle("Select Image", for: .normal)
        selectImageButton.backgroundColor = .systemBlue
        selectImageButton.setTitleColor(.white, for: .normal)
        selectImageButton.layer.cornerRadius = 8
        selectImageButton.addTarget(self, action: #selector(selectImageTapped), for: .touchUpInside)
        selectImageButton.translatesAutoresizingMaskIntoConstraints = false
        
        // Setup create task button
        createTaskButton.setTitle("Create Task", for: .normal)
        createTaskButton.backgroundColor = .systemGreen
        createTaskButton.setTitleColor(.white, for: .normal)
        createTaskButton.layer.cornerRadius = 8
        createTaskButton.addTarget(self, action: #selector(createTaskTapped), for: .touchUpInside)
        createTaskButton.translatesAutoresizingMaskIntoConstraints = false
        
        // Add subviews
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(nameTextField)
        contentView.addSubview(imageView)
        contentView.addSubview(selectImageButton)
        contentView.addSubview(createTaskButton)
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
            selectImageButton.widthAnchor.constraint(equalToConstant: 120),
            selectImageButton.heightAnchor.constraint(equalToConstant: 44),
            
            // Create task button
            createTaskButton.topAnchor.constraint(equalTo: selectImageButton.bottomAnchor, constant: 30),
            createTaskButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            createTaskButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            createTaskButton.heightAnchor.constraint(equalToConstant: 50),
            createTaskButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    @objc private func selectImageTapped() {
        let imagePicker = UIImagePickerController()
        imagePicker.delegate = self
        imagePicker.sourceType = .photoLibrary
        imagePicker.allowsEditing = true
        present(imagePicker, animated: true)
    }
    
    @objc private func createTaskTapped() {
        presenter.didTapCreateTaskButton()
    }
    
    
}

//MARK: AddTaskViewInputProtocol
extension AddTaskViewController: AddTaskViewInputProtocol {
    func showSuccess() {
        showAlert(title: "Success", message: "Task created successfully!")
    }
    
    func showError(message: String) {
        showAlert(title: "Error", message: message)
    }
    
    func showAlert(title: String, message: String, with complition: @escaping () -> Void) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) {_ in 
            complition()
        })

        present(alert, animated: true)
    }

    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

//MARK: UIImagePickerControllerDelegate
extension AddTaskViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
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

extension AddTaskViewController: UITextFieldDelegate {
    
    func textField(_ textField: UITextField,
                       shouldChangeCharactersIn range: NSRange,
                   replacementString string: String) -> Bool {
        let newText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string)
        presenter.textFieldDidChange(newText)
        return true
    }
}
