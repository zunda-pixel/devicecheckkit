public enum Environment: Sendable, Hashable {
  case development
  case production

  var host: String {
    switch self {
    case .development: "api.development.devicecheck.apple.com"
    case .production: "api.devicecheck.apple.com"
    }
  }
}
