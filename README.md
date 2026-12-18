# ActivityHistory

Keep a short history of Codable events shared by an app and its helper processes.
For example, a menu bar app can show the last 30 sync attempts made by a command-line tool.
Both processes use the same local file.
The package has no external dependencies.

## Installation

Add the package to a Swift 6.2 or later project.

```swift
.package(url: "https://github.com/adamtheturtle/ActivityHistory.git", from: "0.2.0")
```

Add `.product(name: "ActivityHistory", package: "ActivityHistory")` to the consuming target.

## Usage

```swift
import ActivityHistory
import Foundation

struct Sync: Codable, Sendable {
    let time: Date
    let succeeded: Bool
}

func recordSync(at file: URL) throws {
    let history = ActivityHistory<Sync>(url: file, limit: 30) { event in
        event.time >= Date().addingTimeInterval(-86400) ? event : nil
    }
    try history.append(Sync(time: Date(), succeeded: true))
    let snapshot = try history.load()
    print(snapshot.entries) // Oldest first
}
```

Pass a file URL inside a trusted directory writable by all participating processes.
Use the same entry type, positive limit and normalization policy everywhere.
Normalization runs on reads and writes while the lock is held.
Keep it fast and idempotent.
Return nil to discard an entry.
Call `try history.clear()` to remove the history.

## Storage and failure handling

- Operations are synchronous. Run them off the main thread. Cooperating writers take an exclusive lock on a sibling `.lock` file and time out after two seconds of contention. Keep the lock file in place.
- Each update writes a private file (mode 0600) and atomically renames it over the previous JSON Lines snapshot. Dates use ISO 8601 with second precision. A write over 1 MiB throws and leaves the previous file intact.
- Reads examine the last 1 MiB and up to the configured limit of nonempty lines. Malformed records count toward the limit. Check `unreadableLines` for skipped records.
- Loading can rewrite expired or sanitized history. If that rewrite fails, `retentionFailed` is true and the returned entries still reflect the policy. Reading a wholly undecodable file leaves it intact. A subsequent append replaces it.

Use this for small, disposable histories on local filesystems.
Every append rewrites the retained entries, so write cost grows with history size.

## Development

Run `swift test` for the package tests and `bash Integration/test.sh` for a ten-process writer test.

Extracted from [buddy-kit](https://github.com/adamtheturtle/buddy-kit).
Released under the [MIT license](LICENSE).

## Displaying untrusted fields

Use `ActivityText.firstLine(message, maxCharacters: 120, maxBytes: 480)` to keep a short error without subsequent lines.
Use `ActivityText.summary(message, maxCharacters: 160, maxBytes: 640)` when whitespace can be collapsed across lines.
Both remove control and format characters and limit UTF-8 bytes before JSON encoding.
Redact private data separately.
