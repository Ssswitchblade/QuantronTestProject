//
//  AddTaskOutputProtocol.swift
//  QuantronTestProject
//
//  Created by Anatoliy Bersenev on 19.10.2025.
//

import UIKit

protocol AddTaskViewOutputProtocol {
    func didTapCreateTaskButton()
    func textFieldDidChange(_ text: String?)
    func didChangeImage(_ image: UIImage)
}
