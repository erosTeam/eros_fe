import UIKit
import Flutter
import flutter_downloader

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        FlutterDownloaderPlugin.setPluginRegistrantCallback(registerPlugins)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
        GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    }

    @objc func step(displaylink: CADisplayLink) {
        // Will be called once a frame has been built while matching desired frame rate
    }
}

@objc class SceneDelegate: FlutterSceneDelegate {
    override func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        super.scene(scene, willConnectTo: session, options: connectionOptions)
        syncAppDelegateWindow(for: scene)
    }

    override func sceneDidDisconnect(_ scene: UIScene) {
        if let appDelegate = UIApplication.shared.delegate as? AppDelegate,
           appDelegate.window === targetWindow(for: scene) {
            appDelegate.window = nil
        }
        super.sceneDidDisconnect(scene)
    }

    override func sceneDidEnterBackground(_ scene: UIScene) {
        super.sceneDidEnterBackground(scene)
        addBlurEffect(for: scene)
    }

    override func sceneDidBecomeActive(_ scene: UIScene) {
        super.sceneDidBecomeActive(scene)
        syncAppDelegateWindow(for: scene)
        SecurityBlurEffect.removeBlurEffect(from: targetWindow(for: scene))
    }

    override func sceneWillEnterForeground(_ scene: UIScene) {
        super.sceneWillEnterForeground(scene)
        SecurityBlurEffect.removeBlurEffect(from: targetWindow(for: scene))
    }

    private func syncAppDelegateWindow(for scene: UIScene) {
        guard scene.session.role == .windowApplication,
              let appDelegate = UIApplication.shared.delegate as? AppDelegate,
              let sceneWindow = targetWindow(for: scene) else {
            return
        }
        appDelegate.window = sceneWindow
    }

    private func targetWindow(for scene: UIScene) -> UIWindow? {
        if let window = window {
            return window
        }
        guard let windowScene = scene as? UIWindowScene else {
            return nil
        }
        return windowScene.windows.first(where: \.isKeyWindow) ?? windowScene.windows.first
    }

    private func addBlurEffect(for scene: UIScene) {
        let blurredInRecentTasksKey = "flutter.blurredInRecentTasks"
        let isBlurredInRecentTasks = UserDefaults.standard.bool(forKey: blurredInRecentTasksKey)
        if isBlurredInRecentTasks {
            SecurityBlurEffect.addBlurEffect(to: targetWindow(for: scene))
        }
    }
}

private func registerPlugins(registry: FlutterPluginRegistry) {
    if (!registry.hasPlugin("FlutterDownloaderPlugin")) {
        FlutterDownloaderPlugin.register(with: registry.registrar(forPlugin: "FlutterDownloaderPlugin")!)
    }
}


