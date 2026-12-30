import Foundation

struct Packet: Codable {
  let id: String
  let value: String
  let time: Double
  init(_ id: String, _ value: String) {
    self.id = id
    self.value = value
    time = Date().timeIntervalSince1970
  }

  func fresh(_ seconds: Double) -> Bool { abs(Date().timeIntervalSince1970 - time) < seconds }
}

// Both targets declare the same App Group in Shared.entitlements and share it
// through UserDefaults. Sideloading tools can request an App Group from the
// entitlements an app declares, while a custom keychain access group needs the
// team-prefixed value baked in at signing time.
enum Box {
  private static let group =
    Bundle.main.object(forInfoDictionaryKey: "VoiceGroup") as? String ?? ""

  private static var store: UserDefaults? { UserDefaults(suiteName: group) }

  @discardableResult static func put(_ key: String, _ packet: Packet) -> Bool {
    guard let store, let data = try? JSONEncoder().encode(packet) else { return false }
    store.set(data, forKey: key)
    store.synchronize()
    return true
  }

  static func get(_ key: String) -> Packet? {
    guard let data = store?.data(forKey: key) else { return nil }
    return try? JSONDecoder().decode(Packet.self, from: data)
  }

  static func clear(_ key: String) { store?.removeObject(forKey: key) }
}
