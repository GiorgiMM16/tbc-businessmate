//
//  DisableSwipeBack.swift
//  BusinessMate
//
//  Created by Giorgi Michitashvili on 3/13/26.
//

import SwiftUI

struct DisableSwipeBack: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        let controller = UIViewController()
        DispatchQueue.main.async {
            controller.navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        }
        return controller
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

extension View {
    func disableSwipeBack() -> some View {
        background(DisableSwipeBack())
    }
}
