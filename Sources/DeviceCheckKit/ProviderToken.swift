/// The JSON Web Token that authorizes a server to Apple. The caller signs `signingInput` with its
/// DeviceCheck key, using ECDSA with P-256 and SHA-256.
public struct ProviderToken: Sendable {
  public let signingInput: [UInt8]

  /// Nil unless both IDs consist of ASCII letters and digits.
  public init?(
    teamID: String,
    keyID: String,
    issuedAt seconds: Int64
  ) {
    guard teamID.isIdentifier(), keyID.isIdentifier() else { return nil }
    let header = #"{"alg":"ES256","kid":"\#(keyID)"}"#
    let claims = #"{"iss":"\#(teamID)","iat":\#(seconds)}"#
    signingInput =
      Base64.encode(Array(header.utf8), .url) + [UInt8(ascii: ".")]
      + Base64.encode(Array(claims.utf8), .url)
  }

  /// The value of the `Authorization` header. The signature is the 64 bytes of r and s.
  public func authorization(signature: [UInt8]) -> String {
    let token = signingInput + [UInt8(ascii: ".")] + Base64.encode(signature, .url)
    return "Bearer " + String(decoding: token, as: UTF8.self)
  }
}
