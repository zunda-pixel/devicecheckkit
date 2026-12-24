enum Base64 {
  enum Alphabet {
    /// With `=` padding.
    case standard
    /// Without padding.
    case url
  }

  static func encode(_ bytes: [UInt8], _ alphabet: Alphabet) -> [UInt8] {
    let last = alphabet == .url ? "-_" : "+/"
    let characters = Array(
      "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789\(last)".utf8)
    var output: [UInt8] = []
    output.reserveCapacity((bytes.count + 2) / 3 * 4)
    var bits: UInt32 = 0
    var count: UInt32 = 0
    for byte in bytes {
      bits = bits << 8 | UInt32(byte)
      count += 8
      while count >= 6 {
        count -= 6
        output.append(characters[Int(bits >> count & 63)])
      }
    }
    if count > 0 { output.append(characters[Int(bits << (6 - count) & 63)]) }
    if alphabet == .standard {
      while !output.count.isMultiple(of: 4) { output.append(UInt8(ascii: "=")) }
    }
    return output
  }
}

extension String {
  /// Whether the text can be part of JSON without escapes.
  func isIdentifier(allowsHyphen: Bool = false) -> Bool {
    !utf8.isEmpty
      && utf8.allSatisfy { byte in
        switch byte {
        case 0x30...0x39, 0x41...0x5A, 0x61...0x7A: true
        case UInt8(ascii: "-"): allowsHyphen
        default: false
        }
      }
  }
}
