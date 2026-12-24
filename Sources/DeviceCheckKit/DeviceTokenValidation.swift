/// A request that asks Apple whether a token comes from an app of the team on an Apple device.
public struct DeviceTokenValidation: Sendable {
  public let url: String
  /// JSON. The method is `POST`.
  public let body: [UInt8]

  /// Nil unless the transaction ID consists of ASCII letters, digits, and hyphens.
  public init?(
    environment: Environment,
    deviceToken: [UInt8],
    transactionID: String,
    timestamp milliseconds: Int64
  ) {
    guard transactionID.isIdentifier(allowsHyphen: true) else { return nil }
    let token = String(decoding: Base64.encode(deviceToken, .standard), as: UTF8.self)
    url = "https://\(environment.host)/v1/validate_device_token"
    body = Array(
      #"{"device_token":"\#(token)","transaction_id":"\#(transactionID)","timestamp":\#(milliseconds)}"#
        .utf8)
  }

  public enum Result: Sendable, Hashable {
    case valid
    /// Apple refused the device token.
    case invalid
    /// Apple refused the key of the server.
    case unauthorized
    /// Apple did not decide. Try again later.
    case unavailable

    public init(status: Int) {
      switch status {
      case 200: self = .valid
      case 400: self = .invalid
      case 401, 403: self = .unauthorized
      default: self = .unavailable
      }
    }
  }
}
