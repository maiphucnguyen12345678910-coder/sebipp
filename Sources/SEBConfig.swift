import Foundation

/// Cấu hình tối thiểu đọc được từ tệp `.seb`.
/// Chỉ giữ các khoá cần cho chế độ thi cơ bản; các khoá khác được bỏ qua an toàn.
struct SEBConfig {
    struct URLRule {
        enum Action: Int {
            case block = 0
            case allow = 1
            case ignore = 2
        }

        let pattern: String
        let action: Action
        let active: Bool

        func matches(_ string: String) -> Bool {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
                return false
            }
            let range = NSRange(string.startIndex..<string.endIndex, in: string)
            return regex.firstMatch(in: string, options: [], range: range) != nil
        }
    }

    let startURL: URL
    let quitURL: URL?
    let filterEnabled: Bool
    let rules: [URLRule]

    /// Trả về `true` nếu trình duyệt được phép mở URL này.
    func isAllowed(_ url: URL) -> Bool {
        if let scheme = url.scheme?.lowercased(), ["about", "data", "blob"].contains(scheme) {
            return true
        }
        guard let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https" else {
            return false
        }
        guard filterEnabled else { return true }

        for rule in rules where rule.active {
            guard rule.matches(url.absoluteString) else { continue }
            switch rule.action {
            case .allow:
                return true
            case .block:
                return false
            case .ignore:
                continue
            }
        }
        // Bộ lọc bật nhưng không có luật nào khớp: mặc định chặn.
        return false
    }
}

extension SEBConfig {
    enum ParseError: LocalizedError {
        case compressed
        case notPlistDictionary
        case missingStartURL

        var errorDescription: String? {
            switch self {
            case .compressed:
                return "Tệp .seb đang được nén (gzip). Bản này chưa hỗ trợ giải nén."
            case .notPlistDictionary:
                return "Tệp không phải plist từ điển hợp lệ."
            case .missingStartURL:
                return "Cấu hình thiếu khoá startURL hoặc URL không hợp lệ."
            }
        }
    }

    static func parse(data: Data) throws -> SEBConfig {
        if data.count >= 2, data[data.startIndex] == 0x1f, data[data.startIndex + 1] == 0x8b {
            throw ParseError.compressed
        }

        var format = PropertyListSerialization.PropertyListFormat.xml
        let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: &format)

        guard let dict = plist as? [String: Any] else {
            throw ParseError.notPlistDictionary
        }

        guard let startString = dict["startURL"] as? String,
              let startURL = URL(string: startString),
              startURL.scheme != nil else {
            throw ParseError.missingStartURL
        }

        let quitURL = (dict["quitURL"] as? String).flatMap(URL.init(string:))
        let filterEnabled = boolValue(dict["URLFilterEnable"]) ?? false

        let rawRules = dict["URLFilterRules"] as? [[String: Any]] ?? []
        let rules: [SEBConfig.URLRule] = rawRules.compactMap { raw in
            guard let expression = raw["expression"] as? String, !expression.isEmpty else {
                return nil
            }
            let active = boolValue(raw["active"]) ?? true
            let actionValue = intValue(raw["action"]) ?? SEBConfig.URLRule.Action.ignore.rawValue
            let action = SEBConfig.URLRule.Action(rawValue: actionValue) ?? .ignore
            return SEBConfig.URLRule(pattern: expression, action: action, active: active)
        }

        return SEBConfig(
            startURL: startURL,
            quitURL: quitURL,
            filterEnabled: filterEnabled,
            rules: rules
        )
    }

    private static func boolValue(_ value: Any?) -> Bool? {
        if let value = value as? Bool { return value }
        if let value = value as? NSNumber { return value.boolValue }
        return nil
    }

    private static func intValue(_ value: Any?) -> Int? {
        if let value = value as? Int { return value }
        if let value = value as? NSNumber { return value.intValue }
        return nil
    }
}
