import Foundation

let arguments = CommandLine.arguments
let store = ActivityHistory<Int>(url: URL(fileURLWithPath: arguments[1]), limit: 200)
if let start = Int(arguments[2]) {
    for value in start ..< start + 20 {
        try store.append(value)
    }
} else {
    let snapshot = try store.load()
    precondition(snapshot.unreadableLines == 0)
    precondition(snapshot.entries.sorted() == Array(0 ..< 200))
}
