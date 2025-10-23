//
//  AddTaskPresenter.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 19.10.2025.
//

import UIKit

final class AddTaskPresenter {

    var interactor: AddTaskInteractorInputProtocol!
    weak var view: AddTaskViewInputProtocol!
    var router: AddTaskRouterInput!

    private var taskName: String?
    private var selectedImage: UIImage?
}

//MARK: AddTaskViewOutputProtocol
extension AddTaskPresenter: AddTaskViewOutputProtocol {
    func didTapCreateTaskButton() {
        guard
            let taskName,
            !taskName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            view?.showAlert(title: "Ошибка", message: "Введите название задачи")
            return
        }

        var imageBase64: String? = nil
        if let selectedImage,
           let imageData = selectedImage.jpegData(compressionQuality: 0.8) {
            imageBase64 = imageData.base64EncodedString()
        }

        interactor.createTask(name: taskName, imageBase64: imageBase64)
    }
    
    func textFieldDidChange(_ text: String?) {
        taskName = text
    }
    
    func didChangeImage(_ image: UIImage) {
        selectedImage = image
    }

    
}

//MARK: AddTaskInteractorOutputProtocol
extension AddTaskPresenter: AddTaskInteractorOutputProtocol {
    func didAddTask(_ result: Result<Void, Error>) {
        switch result {
        case .success():
            view?.showAlert(title: "Успешно!", message: "Задача успешно создана") { [weak self] in
                guard let self else { return }
                self.router.closeVC()
            }
            
        case .failure(let error):
            view?.showError(message: error.localizedDescription)
        }
    }
}
