//
//  TaskDetailsViewOutputProtocol.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 17.10.2025.
//

import UIKit

protocol TaskDetailsViewOutputProtocol {
    func viewDidLoad()
    func didChangeTaskName(_ name: String?)
    func didChangeImage(_ image: UIImage)
    func didChangeCompletedStatus(_ isCompleted: Bool)
    func didTapSaveButton()
    func didTapDeleteButton()
}
