import AVFoundation
import CoreImage.CIFilterBuiltins
import Flutter
import UIKit
import Vision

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
    let messenger = engineBridge.applicationRegistrar.messenger()
    photoPicker.register(with: messenger)
    LinkOpener.register(with: messenger)
  }
}

/// 상품 페이지 열기 — lib/data/link_opener_channel.dart가 부른다. https만 열고, 열었는지를 돌려준다.
enum LinkOpener {
  static func register(with messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "codi_palette/link", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        guard call.method == "open" else {
          result(FlutterMethodNotImplemented)
          return
        }
        guard let url = (call.arguments as? String).flatMap(URL.init(string:)),
          url.scheme?.lowercased() == "https"
        else {
          result(false)
          return
        }
        UIApplication.shared.open(url) { result($0) }
      }
  }
}

/// 사진 고르기 — lib/data/photo_picker_channel.dart가 부른다. JPEG로 줄여 돌려준다(긴 변은 기본 800px).
final class PhotoPicker: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
  private var pending: FlutterResult?
  private var maxSide: CGFloat = 800

  func register(with messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "codi_palette/photo", binaryMessenger: messenger)
      .setMethodCallHandler { [weak self] call, result in
        let side = CGFloat(call.arguments as? Int ?? 800)
        switch call.method {
        case "camera": self?.open(.camera, side, result)
        case "gallery": self?.open(.photoLibrary, side, result)
        case "cutout": Cutout.run((call.arguments as? FlutterStandardTypedData)?.data, result)
        // 일기의 전신 사진은 한 쪽을 다 채우므로 크게, 테두리는 가늘게
        case "cutoutTall": Cutout.run((call.arguments as? FlutterStandardTypedData)?.data, side: 900, edge: 0.014, result)
        default: result(FlutterMethodNotImplemented)
        }
      }
  }

  private func open(
    _ source: UIImagePickerController.SourceType, _ side: CGFloat, _ result: @escaping FlutterResult
  ) {
    guard UIImagePickerController.isSourceTypeAvailable(source) else {
      result(FlutterError(code: "unavailable", message: "이 기기에서는 카메라를 쓸 수 없습니다.", details: nil))
      return
    }
    // 권한을 거절해 둔 채로 열면 까만 화면만 나온다
    if source == .camera,
      [.denied, .restricted].contains(AVCaptureDevice.authorizationStatus(for: .video)) {
      result(FlutterError(code: "denied", message: "설정에서 카메라 권한을 켜 주세요.", details: nil))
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
    maxSide = side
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
    let scale = min(1, maxSide / max(image.size.width, image.size.height))
    let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = true
    return UIGraphicsImageRenderer(size: size, format: format)
      .jpegData(withCompressionQuality: 0.82) { context in
        UIColor.white.setFill()  // 투명한 그림은 흰 바탕에 얹는다
        context.fill(CGRect(origin: .zero, size: size))
        image.draw(in: CGRect(origin: .zero, size: size))
      }
  }
}

/// 옷만 오려 스티커로 — iOS 17부터 기기 안의 Vision이 주인공을 찾는다(사진을 밖으로 보내지 않는다).
/// 못 찾거나 쓸 수 없는 기기면 nil을 돌려주고, 앱이 Dart 방식(photo_cutout.dart)으로 다시 해 본다.
enum Cutout {
  static func run(
    _ data: Data?, side: CGFloat = 640, edge: CGFloat? = nil, _ result: @escaping FlutterResult
  ) {
    guard #available(iOS 17.0, *), let data else {
      result(nil)
      return
    }
    DispatchQueue.global(qos: .userInitiated).async {
      let png = try? sticker(data, side: side, outline: edge.map { side * $0 })
      DispatchQueue.main.async { result(png.map { FlutterStandardTypedData(bytes: $0) }) }
    }
  }

  @available(iOS 17.0, *)
  private static func sticker(_ data: Data, side: CGFloat, outline: CGFloat?) throws -> Data? {
    guard let photo = CIImage(data: data, options: [.applyOrientationProperty: true]) else { return nil }
    let handler = VNImageRequestHandler(ciImage: photo)
    let request = VNGenerateForegroundInstanceMaskRequest()
    try handler.perform([request])
    guard let found = request.results?.first, !found.allInstances.isEmpty else { return nil }
    let cut = CIImage(cvPixelBuffer: try found.generateMaskedImage(
      ofInstances: found.allInstances, from: handler, croppedToInstancesExtent: true))
    let edge = outline ?? side * 0.03  // 테두리나 그림자가 들어갈 여백
    let scale = min(1, (side - 2 * edge) / max(cut.extent.width, cut.extent.height))
    let small = cut.transformed(by: .init(scaleX: scale, y: scale))
    let box = small.extent.insetBy(dx: -edge - 2, dy: -edge - 2)
    guard outline != nil else {
      // 옷은 테두리 없이, 옅은 그림자만 조금 아래에 깐다
      let dark = CIFilter.colorMatrix()
      dark.inputImage = small
      let none = CIVector(x: 0, y: 0, z: 0, w: 0)
      (dark.rVector, dark.gVector, dark.bVector) = (none, none, none)
      dark.aVector = CIVector(x: 0, y: 0, z: 0, w: 0.26)
      guard
        let shade = dark.outputImage?.transformed(by: .init(translationX: 0, y: -side * 0.008))
          .applyingGaussianBlur(sigma: side * 0.009),
        let space = CGColorSpace(name: CGColorSpace.sRGB)
      else { return nil }
      return CIContext().pngRepresentation(
        of: small.composited(over: shade).cropped(to: box), format: .RGBA8, colorSpace: space)
    }
    // 전신 사진: 오린 모양을 조금 부풀려 하얗게 칠하면 스티커 테두리가 된다
    let grow = CIFilter.morphologyMaximum()
    grow.inputImage = small.composited(over: CIImage(color: .clear).cropped(to: box))
    grow.radius = Float(edge)
    let white = CIFilter.colorMatrix()
    white.inputImage = grow.outputImage?.cropped(to: box)
    let alpha = CIVector(x: 0, y: 0, z: 0, w: 1)
    (white.rVector, white.gVector, white.bVector, white.aVector) = (alpha, alpha, alpha, alpha)
    guard let border = white.outputImage?.applyingGaussianBlur(sigma: 0.6),
      let space = CGColorSpace(name: CGColorSpace.sRGB)
    else { return nil }
    return CIContext().pngRepresentation(
      of: small.composited(over: border).cropped(to: box), format: .RGBA8, colorSpace: space)
  }
}
