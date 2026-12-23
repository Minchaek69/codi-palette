import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let photoPicker = PhotoPicker()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    photoPicker.register(with: engineBridge.applicationRegistrar.messenger())
  }
}

/// 사진 고르기 — lib/data/photo_picker_channel.dart가 부른다. 긴 변 800px JPEG로 줄여 돌려준다.
final class PhotoPicker: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
  private var pending: FlutterResult?

  func register(with messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "codi_palette/photo", binaryMessenger: messenger)
      .setMethodCallHandler { [weak self] call, result in
        switch call.method {
        case "camera": self?.open(.camera, result)
        case "gallery": self?.open(.photoLibrary, result)
        default: result(FlutterMethodNotImplemented)
        }
      }
  }

  private func open(_ source: UIImagePickerController.SourceType, _ result: @escaping FlutterResult) {
    guard UIImagePickerController.isSourceTypeAvailable(source) else {
      result(FlutterError(code: "unavailable", message: "이 기기에서는 카메라를 쓸 수 없습니다.", details: nil))
      return
    }
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .first { $0.isKeyWindow }
    guard pending == nil, let root = window?.rootViewController else {
      result(nil)
      return
    }
    pending = result
    let picker = UIImagePickerController()
    picker.sourceType = source
    picker.delegate = self
    picker.modalPresentationStyle = .fullScreen
    root.present(picker, animated: true)
  }

  func imagePickerController(
    _ picker: UIImagePickerController,
    didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
  ) {
    let image = info[.originalImage] as? UIImage
    finish(picker, image.flatMap(shrink).map { FlutterStandardTypedData(bytes: $0) })
  }

  func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
    finish(picker, nil)
  }

  private func finish(_ picker: UIImagePickerController, _ value: Any?) {
    picker.dismiss(animated: true)
    pending?(value)
    pending = nil
  }

  private func shrink(_ image: UIImage) -> Data? {
    let scale = min(1, 800 / max(image.size.width, image.size.height))
    let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: size, format: format)
      .jpegData(withCompressionQuality: 0.82) { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
  }
}
