import Filestack
import FilestackSDK
import Flutter
import Foundation
import UIKit
public class SwiftFilestackFlutterPlugin: NSObject, FlutterPlugin {
    var methodChannel: FlutterMethodChannel
    
    init(channel: FlutterMethodChannel) {
        self.methodChannel = channel
    }
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "filestack_flutter", binaryMessenger: registrar.messenger())
        let instance = SwiftFilestackFlutterPlugin(channel: channel)
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let viewController = ViewController()
        viewController.methodChannel = methodChannel
        
        let appdelegate = UIApplication.shared.delegate
        
        appdelegate?.window?!.rootViewController?.addChild(viewController)
        

        if call.method == "launchFilestack" {
            let data = call.arguments as! [String: Any]
            viewController.openPicker(result: result, data: data, viewController: viewController)
        }
    }
}

class ViewController: UIViewController, PickerNavigationControllerDelegate {
    func pickerPickedFiles(picker: PickerNavigationController, fileURLs: [URL]) {
      
    }
    
    var methodChannel: FlutterMethodChannel?

    func pickerStoredFile(picker: PickerNavigationController, response: StoreResponse) {
        print(response)
    }
    
    func pickerUploadedFiles(picker _: PickerNavigationController, responses : [JSONResponse]) {
        responses.forEach { response in
            methodChannel?.invokeMethod("uploadStatusReceiver", arguments: response.json)
        }
    }
    

    override func present(_ viewControllerToPresent: UIViewController, animated _: Bool, completion: (() -> Void)? = nil) {
        if let viewController = viewControllerToPresent as? PickerNavigationController {
            viewController.modalPresentationStyle = .pageSheet
        }
        super.present(viewControllerToPresent, animated: true, completion: completion)
    }

    public func openPicker(result _: FlutterResult, data: [String: Any], viewController: ViewController) {
        let encodedPolicy: String = data["policy"] as! String
        let signature: String = data["signature"] as! String
        let security = Security(encodedPolicy: encodedPolicy, signature: signature)
        var urlTypes: NSArray = []
        var nsDictionary: NSDictionary?
         if let path = Bundle.main.path(forResource: "Info", ofType: "plist") {
             nsDictionary = NSDictionary(contentsOfFile: path)
             urlTypes = nsDictionary?["CFBundleURLTypes"] as! NSArray
         }
        
         var callbackURLScheme: String = ""

         urlTypes.forEach { urlType in
             if (urlType as! Dictionary<String, Any>)["CFBundleURLName"] as? String == "com.filestack.Flutter" {
                 callbackURLScheme = ((urlType as! Dictionary<String, Any>)["CFBundleURLSchemes"] as! NSArray).firstObject as! String
             }
         }
        
        let config = Filestack.Config.builder
            .with(callbackURLScheme: callbackURLScheme)
            .with(videoQuality: .typeHigh)
            .with(imageURLExportPreset: .compatible)
            .with(maximumSelectionLimit: 5)
            .withEditorEnabled()
            .with(availableCloudSources: [.dropbox, .googleDrive, .facebook, .instagram, .googlePhotos, .oneDrive, .amazonDrive])
            .with(availableLocalSources: [.photoLibrary, .documents, .camera ])
            .build()

        let apiKey: String = nsDictionary?.object(forKey: "FilestackApiKey") as? String ?? "";

        let client = Filestack.Client(apiKey: apiKey, security: security, config: config)

        let storeOptions = StorageOptions(location: .s3, region: "us-east-1", container: "usa-digital-signage-uploads", path: data["path"] as? String, access: .public)

        let picker = client.picker(storeOptions: storeOptions)

        picker.pickerDelegate = self

        viewController.present(picker, animated: true)
    }
}
