//
//  CameraPermission.swift
//  Be-The-Impact
//

import AVFoundation

/// Behind a protocol so the view model can be tested without a real camera.
protocol CameraPermitting {
    /// Shows the iOS permission prompt the first time. After that, returns the earlier answer.
    func request() async -> Bool
}

struct CameraPermission: CameraPermitting {
    func request() async -> Bool {
        await AVCaptureDevice.requestAccess(for: .video)
    }
}
