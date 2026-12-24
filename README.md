## DeviceCheckKit(Server Side)

[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fzunda-pixel%2Fdevicecheckkit%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/zunda-pixel/devicecheckkit)
[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fzunda-pixel%2Fdevicecheckkit%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/zunda-pixel/devicecheckkit)

```swift
let deviceCheck = DeviceCheck(
  httpClient: .urlSession(.shared),
  environmet: .development,
  teamId: "PSDFSDIZ2",
  p8KeyId: "C6KIJDSFU3U",
  p8PrivateKey: Data("""
-----BEGIN PRIVATE KEY-----
MIGTAgEA1iWERDFijafjkwdwIBAQQgoM7Jt05epfNvxVEL
idr/RupT
-----END PRIVATE KEY-----
""".utf8)
)

func registDeviceToken(deviceToken: Data) {
  try await deviceCheck.updateTwoBits(deviceToken: deviceToken)
}
````

### Embedded Swift

Without the default trait `Client`, the package has no dependencies and builds in Embedded Swift. It then only makes the request, and you sign and send it.

```swift
.package(url: "https://github.com/zunda-pixel/devicecheckkit", from: "...", traits: [])
```

```swift
let provider = ProviderToken(
  teamID: "PSDFSDIZ2",
  keyID: "C6KIJDSFU3U",
  issuedAt: seconds
)!
let authorization = provider.authorization(signature: try await sign(provider.signingInput))
let validation = DeviceTokenValidation(
  environment: .production,
  deviceToken: token,
  transactionID: id,
  timestamp: milliseconds
)!
// POST validation.body to validation.url with the Authorization header.
let result = DeviceTokenValidation.Result(status: status)
```
