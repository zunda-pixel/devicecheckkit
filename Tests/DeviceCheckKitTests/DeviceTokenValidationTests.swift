import DeviceCheckKit
import Foundation
import Testing

@Suite struct DeviceTokenValidationTests {
  @Test func bodyHasTheFieldsThatAppleRequires() throws {
    for count in 0...4 {
      let token = [UInt8](repeating: 0xFB, count: count)
      let request = try #require(
        DeviceTokenValidation(
          environment: .production,
          deviceToken: token,
          transactionID: "5b737ca6-a4c7-488e-b928-8452960c4be9",
          timestamp: 1_487_716_472_000
        )
      )
      let json = try #require(
        JSONSerialization.jsonObject(with: Data(request.body)) as? [String: Any])
      #expect(json["device_token"] as? String == Data(token).base64EncodedString())
      #expect(json["transaction_id"] as? String == "5b737ca6-a4c7-488e-b928-8452960c4be9")
      #expect(json["timestamp"] as? Int64 == 1_487_716_472_000)
      #expect(json.count == 3)
    }
  }

  @Test(arguments: [
    (
      Environment.development,
      "https://api.development.devicecheck.apple.com/v1/validate_device_token"
    ),
    (.production, "https://api.devicecheck.apple.com/v1/validate_device_token"),
  ])
  func eachEnvironmentHasItsHost(environment: Environment, url: String) {
    let request = DeviceTokenValidation(
      environment: environment,
      deviceToken: [1],
      transactionID: "a",
      timestamp: 0
    )
    #expect(request?.url == url)
  }

  @Test(arguments: ["", "a\"b", "a\\", "a b", "é"])
  func textThatNeedsEscapesIsRefused(text: String) {
    #expect(
      DeviceTokenValidation(
        environment: .production,
        deviceToken: [1],
        transactionID: text,
        timestamp: 0
      ) == nil
    )
    #expect(ProviderToken(teamID: text, keyID: "KEY", issuedAt: 0) == nil)
    #expect(ProviderToken(teamID: "TEAM", keyID: text, issuedAt: 0) == nil)
  }

  @Test func onlyStatus200IsValid() {
    #expect(DeviceTokenValidation.Result(status: 200) == .valid)
    #expect(DeviceTokenValidation.Result(status: 400) == .invalid)
    #expect(DeviceTokenValidation.Result(status: 401) == .unauthorized)
    #expect(DeviceTokenValidation.Result(status: 403) == .unauthorized)
    for status in [0, 201, 204, 302, 404, 429, 500, 503] {
      #expect(DeviceTokenValidation.Result(status: status) == .unavailable)
    }
  }

  @Test func providerTokenIsAJSONWebToken() throws {
    let token = try #require(
      ProviderToken(teamID: "TEAM000001", keyID: "KEY0000001", issuedAt: 1_700_000_000))
    let authorization = token.authorization(signature: [UInt8](repeating: 0xFF, count: 64))
    #expect(authorization.hasPrefix("Bearer "))
    let parts = authorization.dropFirst("Bearer ".count).split(separator: ".").map(String.init)
    #expect(parts.count == 3)
    #expect(Array("\(parts[0]).\(parts[1])".utf8) == token.signingInput)
    #expect(try decode(parts[0]) == #"{"alg":"ES256","kid":"KEY0000001"}"#)
    #expect(try decode(parts[1]) == #"{"iss":"TEAM000001","iat":1700000000}"#)
    #expect(parts[2] == String(repeating: "_", count: 85) + "w")
  }

  private func decode(_ text: String) throws -> String {
    var text = text.replacingOccurrences(of: "-", with: "+").replacingOccurrences(
      of: "_", with: "/")
    while !text.count.isMultiple(of: 4) { text += "=" }
    return String(decoding: try #require(Data(base64Encoded: text)), as: UTF8.self)
  }
}
