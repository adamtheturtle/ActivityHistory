import ActivityHistory
import Testing

@Test func `first nonblank line`() {
    #expect(ActivityText.firstLine(" \r\n\tbad\u{202E}reason\r\nprivate", maxCharacters: 80, maxBytes: 128) == "badreason")
    #expect(ActivityText.firstLine("  \n\u{200B}", maxCharacters: 2, maxBytes: 8) == nil)
    #expect(ActivityText.firstLine("🚀🚀", maxCharacters: 2, maxBytes: 7) == "🚀")
    #expect(ActivityText.firstLine("abc", maxCharacters: 2, maxBytes: 7) == "ab")
}

@Test func `bounded summary`() {
    #expect(ActivityText.summary("a\t\n b\u{202E}c", maxCharacters: 50, maxBytes: 50) == "a bc")
    #expect(ActivityText.summary("abcdef", maxCharacters: 3, maxBytes: 8) == "abc…")
    #expect(ActivityText.summary("abc", maxCharacters: 1, maxBytes: 1) == "a")
    let long = "a" + String(repeating: "\u{301}", count: 10000)
    #expect(ActivityText.summary(long, maxCharacters: 10, maxBytes: 40).utf8.count <= 40)
}
