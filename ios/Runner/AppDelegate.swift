import AVFoundation
import Flutter
import Speech
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterStreamHandler {
  private var eventSink: FlutterEventSink?
  private let defaults = UserDefaults.standard
  private let audioEngine = AVAudioEngine()
  private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
  private var recognitionTask: SFSpeechRecognitionTask?
  private var meetingStartedAt: Date?
  private var lastTranscript = ""

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      let calls = FlutterMethodChannel(name: "keyless", binaryMessenger: controller.binaryMessenger)
      calls.setMethodCallHandler { [weak self] call, result in
        self?.handle(call, result: result)
      }
      let events = FlutterEventChannel(name: "keyless/events", binaryMessenger: controller.binaryMessenger)
      events.setStreamHandler(self)
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    eventSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }

  private func emit(_ what: String, _ value: Any? = nil) {
    DispatchQueue.main.async { [weak self] in
      self?.eventSink?(["what": what, "value": value as Any])
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "status":
      let mic = AVAudioSession.sharedInstance().recordPermission == .granted
      result([
        "microphone": mic,
        "accessibility": true,
        "running": true,
        "battery": true,
      ])
    case "settings":
      result(allSettings())
    case "set":
      if let args = call.arguments as? [String: Any], let key = args["key"] as? String {
        defaults.set(args["value"], forKey: "wf_\(key)")
        emit("settings", key)
      }
      result(nil)
    case "history":
      result(defaults.array(forKey: "wf_history") ?? [])
    case "removeHistory":
      if let id = (call.arguments as? NSNumber)?.int64Value {
        var list = (defaults.array(forKey: "wf_history") as? [[String: Any]]) ?? []
        list.removeAll { ($0["id"] as? NSNumber)?.int64Value == id }
        defaults.set(list, forKey: "wf_history")
        emit("history")
      }
      result(nil)
    case "clearHistory":
      defaults.set([], forKey: "wf_history")
      emit("history")
      result(nil)
    case "packs":
      result([[
        "id": "en",
        "bytes": 0,
        "bundled": true,
        "installed": true,
        "got": NSNull(),
        "languages": [["code": "en", "name": "English", "native": "English"]],
      ]])
    case "download", "stopDownload", "removePack", "openAccessibility", "askBattery":
      result(nil)
    case "openAppInfo":
      if let url = URL(string: UIApplication.openSettingsURLString) {
        UIApplication.shared.open(url)
      }
      result(nil)
    case "askMicrophone":
      AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
        SFSpeechRecognizer.requestAuthorization { _ in
          DispatchQueue.main.async {
            self?.emit("service")
            result(granted)
          }
        }
      }
    case "meetings":
      result(defaults.array(forKey: "wf_meetings") ?? [])
    case "saveMeeting":
      if let meeting = call.arguments as? [String: Any] {
        var list = (defaults.array(forKey: "wf_meetings") as? [[String: Any]]) ?? []
        let id = (meeting["id"] as? NSNumber)?.int64Value ?? Int64(Date().timeIntervalSince1970 * 1000)
        list.removeAll { ($0["id"] as? NSNumber)?.int64Value == id }
        list.insert(meeting, at: 0)
        defaults.set(list, forKey: "wf_meetings")
        emit("meetings")
      }
      result(nil)
    case "deleteMeeting":
      if let id = (call.arguments as? NSNumber)?.int64Value {
        var list = (defaults.array(forKey: "wf_meetings") as? [[String: Any]]) ?? []
        list.removeAll { ($0["id"] as? NSNumber)?.int64Value == id }
        defaults.set(list, forKey: "wf_meetings")
        emit("meetings")
      }
      result(nil)
    case "startMeeting":
      result(startSpeechCapture())
    case "flushMeetingSegment":
      flushSegment()
      _ = startSpeechCapture()
      result(nil)
    case "stopMeeting":
      stopSpeechCapture()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func allSettings() -> [String: Any] {
    let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    return [
      "enabled": defaults.object(forKey: "wf_enabled") as? Bool ?? true,
      "removeFillers": defaults.object(forKey: "wf_removeFillers") as? Bool ?? true,
      "smartFormatting": defaults.object(forKey: "wf_smartFormatting") as? Bool ?? true,
      "interactionSounds": defaults.object(forKey: "wf_interactionSounds") as? Bool ?? true,
      "livePreview": defaults.object(forKey: "wf_livePreview") as? Bool ?? true,
      "haptics": defaults.object(forKey: "wf_haptics") as? Bool ?? true,
      "keepHistory": defaults.object(forKey: "wf_keepHistory") as? Bool ?? true,
      "setupDone": defaults.object(forKey: "wf_setupDone") as? Bool ?? false,
      "bubbleScale": defaults.object(forKey: "wf_bubbleScale") as? Double ?? 1.0,
      "style": defaults.string(forKey: "wf_style") ?? "casual",
      "aiProvider": defaults.string(forKey: "wf_aiProvider") ?? "offline",
      "aiApiKey": defaults.string(forKey: "wf_aiApiKey") ?? "",
      "aiModel": defaults.string(forKey: "wf_aiModel") ?? "",
      "aiBaseUrl": defaults.string(forKey: "wf_aiBaseUrl") ?? "",
      "version": version,
      "languages": defaults.stringArray(forKey: "wf_languages") ?? ["en"],
      "words": defaults.stringArray(forKey: "wf_words") ?? [],
      "snippets": defaults.array(forKey: "wf_snippets") ?? [],
      "notes": defaults.array(forKey: "wf_notes") ?? [],
    ]
  }

  private func startSpeechCapture() -> Bool {
    guard AVAudioSession.sharedInstance().recordPermission == .granted else { return false }
    stopSpeechCapture(emitStop: false)
    meetingStartedAt = meetingStartedAt ?? Date()
    lastTranscript = ""

    let session = AVAudioSession.sharedInstance()
    try? session.setCategory(.record, mode: .measurement, options: .duckOthers)
    try? session.setActive(true, options: .notifyOthersOnDeactivation)

    let req = SFSpeechAudioBufferRecognitionRequest()
    req.shouldReportPartialResults = true
    recognitionRequest = req

    let input = audioEngine.inputNode
    let format = input.outputFormat(forBus: 0)
    input.removeTap(onBus: 0)
    input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
      self?.recognitionRequest?.append(buffer)
      if let data = buffer.floatChannelData?[0] {
        let count = Int(buffer.frameLength)
        var sum: Float = 0
        for i in 0..<count { sum += abs(data[i]) }
        let level = count > 0 ? min(1.0, Double(sum / Float(count)) * 8.0) : 0.0
        self?.emit("meetingLevel", level)
      }
    }

    audioEngine.prepare()
    try? audioEngine.start()

    let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    recognitionTask = recognizer?.recognitionTask(with: req) { [weak self] res, _ in
      guard let self, let res else { return }
      let text = res.bestTranscription.formattedString
      self.lastTranscript = text
      self.emit("meetingPreview", text)
    }
    return true
  }

  private func flushSegment() {
    let text = lastTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
    let ts = Int(Date().timeIntervalSince(meetingStartedAt ?? Date()))
    stopSpeechCapture(emitStop: false)
    if !text.isEmpty {
      emit("meetingSegment", ["text": text, "timestampSec": ts])
    }
    emit("meetingPreview", "")
  }

  private func stopSpeechCapture(emitStop: Bool = true) {
    if audioEngine.isRunning {
      audioEngine.stop()
      audioEngine.inputNode.removeTap(onBus: 0)
    }
    recognitionRequest?.endAudio()
    recognitionRequest = nil
    recognitionTask?.cancel()
    recognitionTask = nil
    if emitStop {
      let text = lastTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
      let ts = Int(Date().timeIntervalSince(meetingStartedAt ?? Date()))
      if !text.isEmpty {
        emit("meetingSegment", ["text": text, "timestampSec": ts])
      }
      lastTranscript = ""
      meetingStartedAt = nil
      emit("meetingPreview", "")
      emit("meetingStopped")
    }
  }
}
