//
//  TaskDetailsPresenter.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import UIKit

final class TaskDetailsPresenter {

    var interactor: TaskDetailsInteractorInputProtocol!
    weak var view: TaskDetailsViewInputProtocol?
    var router: TaskDetailsRouterInputProtocol!

    private var completed: Bool?
    private var name: String?
    private var selectedImage: UIImage?
}

//MARK: TaskDetailsViewOutputProtocol
extension TaskDetailsPresenter: TaskDetailsViewOutputProtocol {
    func viewDidLoad() {
        interactor.getTask()
    }

    func didChangeCompletedStatus(_ isCompleted: Bool) {
        completed = isCompleted
    }

    func didChangeTaskName(_ name: String?) {
        self.name = name
    }

    func didChangeImage(_ image: UIImage) {
        self.selectedImage = image
    }

    func didTapSaveButton() {
        guard
            let name,
            !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            let completed
        else {
            view?.showAlert(title: "...", message: "Enter the task name")
            return
        }
        
        var imageBase64: String? = nil
        if let selectedImage,
           let imageData = selectedImage.jpegData(compressionQuality: 0.8) {
            imageBase64 = imageData.base64EncodedString()
        }

        interactor.saveTaskChanges(
            name: name,
            image: imageBase64,
            isCompleted: completed,
            isLocallyDeleted: false
        )
    }

    func didTapDeleteButton() {
        interactor.saveTaskChanges(
            name: name ?? "",
            image: nil,
            isCompleted: completed ?? true,
            isLocallyDeleted: true
        )
    }
}

//MARK: TaskDetailsViewOutputProtocol
extension TaskDetailsPresenter: TaskDetailsInteractorOutputProtocol {
    func didGetTask(_ model: TaskModel) {
        completed = model.completed
        name = model.name

        if let imageBase64 = model.photoBase64,
           let data = Data(base64Encoded: imageBase64) {
            selectedImage = UIImage(data: data)
        }

        view?.configureWithTask(name: model.name, image: selectedImage, isCompleted: model.completed)
    }

    func didUpdateTask(_ result: Result<Void, any Error>) {
        switch result {
        case .success():
            view?.showAlert(title: "Success!", message: "The task has been updated") { [weak self] in
                self?.router.closeVC()
            }
        case .failure(let error):
            view?.showAlert(title: "Error", message: error.localizedDescription)
        }
    }

    func didDeleteTask(_ result: Result<Void, any Error>) {
        switch result {
        case .success():
            view?.showAlert(title: "Success!", message: "The task has been deleted") { [weak self] in
                self?.router.closeVC()
            }
        case .failure(let error):
            view?.showAlert(title: "Error", message: error.localizedDescription)
        }
    }

    func didGetError(_ error: any Error) {
        view?.showAlert(title: "Error", message: error.localizedDescription)
    }
}
