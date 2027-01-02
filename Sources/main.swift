import AppKit
import CryptoKit
import Foundation
import ImageIO
import SwiftUI
import UniformTypeIdentifiers

let MEMOCRAFT_VERSION = "1.3.1"

// MARK: - Localization (Auto / EN / 简体中文 / 繁體中文 / 日本語 / 한국어)

enum AppLang: String, CaseIterable, Identifiable {
    case auto = "auto"
    case en = "en"
    case zhHans = "zh-Hans"
    case zhHant = "zh-Hant"
    case ja = "ja"
    case ko = "ko"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .auto: return "Auto / 自动"
        case .en: return "English"
        case .zhHans: return "简体中文"
        case .zhHant: return "繁體中文"
        case .ja: return "日本語"
        case .ko: return "한국어"
        }
    }

    var resolved: AppLang {
        if self != .auto { return self }
        let pref = Locale.preferredLanguages.first?.lowercased() ?? "en"
        if pref.hasPrefix("zh-hant") || pref.hasPrefix("zh-tw") || pref.hasPrefix("zh-hk") { return .zhHant }
        if pref.hasPrefix("zh") { return .zhHans }
        if pref.hasPrefix("ja") { return .ja }
        if pref.hasPrefix("ko") { return .ko }
        return .en
    }
}

struct Str {
    let lang: AppLang
    private var r: AppLang { lang.resolved }

    func t(_ key: String) -> String {
        let map: [AppLang: [String: String]] = [
            .en: [
                "all_notes": "All",
                "pinned": "Pinned",
                "trash": "Trash",
                "new_note": "New",
                "search_notes": "Search notes or #tags…",
                "untitled": "Untitled Note",
                "empty_preview": "Write something…",
                "no_notes": "No notes here yet",
                "create_first": "New Note",
                "focus_mode": "Zen Mode",
                "preview_md": "Preview",
                "edit_md": "Edit",
                "pin": "Pin",
                "unpin": "Unpin",
                "export_file": "Export .md / .txt…",
                "open_file": "Open File…",
                "insert_image": "Insert Image…",
                "attachments_label": "Attachments (%d)",
                "move_trash": "Move to Trash",
                "restore_note": "Restore",
                "delete_forever": "Delete Permanently",
                "empty_trash": "Empty Trash",
                "open_folder": "Reveal Local Folder",
                "words_chars": "%d chars · %d lines",
                "saved": "Saved",
                "theme_light": "Arctic Paper",
                "theme_dark": "Polar Night",
                "theme_system": "System",
                "appearance": "Appearance",
                "language": "Language",
                "tags": "Tags",
                "welcome_body": """
# Welcome to MemoCraft

A fast, local-first macOS note studio crafted for effortless everyday writing — open and capture ideas right away.

- Type `#tags` anywhere in your note (e.g. #welcome #ideas #todo) to filter instantly from the top tag bar.
- Paste screenshots (`⌘V`), drag images in, or press `⇧⌘I` to attach local images seamlessly.
- Toggle **Zen Mode** (`⌘\\`) for a distraction-free single sheet.
- Every note is stored cleanly as plain `.md` + local images under `~/Documents/MemoCraft`.
""",
            ],
            .zhHans: [
                "all_notes": "全部",
                "pinned": "置顶",
                "trash": "回收站",
                "new_note": "新建",
                "search_notes": "搜索内容或 #标签…",
                "untitled": "无标题便签",
                "empty_preview": "记点什么…",
                "no_notes": "这里还没有内容",
                "create_first": "新建一条记录",
                "focus_mode": "纯净单页模式",
                "preview_md": "图文预览",
                "edit_md": "编辑",
                "pin": "置顶",
                "unpin": "取消置顶",
                "export_file": "导出 .md / .txt…",
                "open_file": "打开本地文件…",
                "insert_image": "插入图片…",
                "attachments_label": "本篇图片 (%d)",
                "move_trash": "移入回收站",
                "restore_note": "恢复",
                "delete_forever": "彻底删除",
                "empty_trash": "清空回收站",
                "open_folder": "在访达中打开笔记目录",
                "words_chars": "%d 字 · %d 行",
                "saved": "已实时保存",
                "theme_light": "雪原霜白",
                "theme_dark": "极夜冰蓝",
                "theme_system": "跟随系统",
                "appearance": "外观",
                "language": "语言",
                "tags": "标签",
                "welcome_body": """
# 欢迎使用 MemoCraft 轻笺

为高效日常记录打造的原生轻量笔记工具——打开即写，图文并茂，零干扰。

- 在正文任意处写 `#标签`（如 #欢迎 #灵感 #待办），顶部胶囊栏自动归类筛选，无需手动建文件夹。
- 支持直接 `⌘V` 粘贴截图、拖拽图片入框，或按 `⇧⌘I` 插入本地图片，自动归档保存。
- 点击「**纯净单页模式**」（或按 `⌘\\`）一键收起列表，专注眼前这一页。
- 所有记录均以标准 `.md` 与本地图片保存在 `~/Documents/MemoCraft`，数据完全归你所有。
""",
            ],
            .zhHant: [
                "all_notes": "全部",
                "pinned": "置頂",
                "trash": "垃圾桶",
                "new_note": "新增",
                "search_notes": "搜尋內容或 #標籤…",
                "untitled": "無標題便箋",
                "empty_preview": "記點什麼…",
                "no_notes": "這裡還沒有內容",
                "create_first": "新增一則記錄",
                "focus_mode": "純淨單頁模式",
                "preview_md": "圖文預覽",
                "edit_md": "編輯",
                "pin": "置頂",
                "unpin": "取消置頂",
                "export_file": "匯出 .md / .txt…",
                "open_file": "開啟本地檔案…",
                "insert_image": "插入圖片…",
                "attachments_label": "本篇圖片 (%d)",
                "move_trash": "移至垃圾桶",
                "restore_note": "還原",
                "delete_forever": "永久刪除",
                "empty_trash": "清空垃圾桶",
                "open_folder": "在 Finder 打開筆記目錄",
                "words_chars": "%d 字 · %d 行",
                "saved": "已即時儲存",
                "theme_light": "雪原霜白",
                "theme_dark": "極夜冰藍",
                "theme_system": "跟隨系統",
                "appearance": "外觀",
                "language": "語言",
                "tags": "標籤",
                "welcome_body": "# 歡迎使用 MemoCraft 輕箋\n\n打開即寫，支援 `#標籤` 頂部篩選、貼上截圖與純淨單頁模式。 #歡迎 #靈感\n",
            ],
            .ja: [
                "all_notes": "すべて",
                "pinned": "ピン留め",
                "trash": "ゴミ箱",
                "new_note": "新規",
                "search_notes": "メモや #タグ を検索…",
                "untitled": "無題のメモ",
                "empty_preview": "書き始める…",
                "no_notes": "メモはまだありません",
                "create_first": "メモを作成",
                "focus_mode": "集中シングルページ",
                "preview_md": "プレビュー",
                "edit_md": "編集",
                "pin": "ピン留め",
                "unpin": "ピン解除",
                "export_file": ".md / .txt 書き出し…",
                "open_file": "ファイルを開く…",
                "insert_image": "画像を挿入…",
                "attachments_label": "添付画像 (%d)",
                "move_trash": "ゴミ箱へ移動",
                "restore_note": "復元",
                "delete_forever": "完全に削除",
                "empty_trash": "ゴミ箱を空にする",
                "open_folder": "保存フォルダを開く",
                "words_chars": "%d 文字 · %d 行",
                "saved": "自動保存済",
                "theme_light": "アークティック白",
                "theme_dark": "ポーラーナイト",
                "theme_system": "システム",
                "appearance": "外観",
                "language": "言語",
                "tags": "タグ",
                "welcome_body": "# MemoCraft へようこそ\n\n開いてすぐ書けるネイティブ軽量ノート。`#タグ` の即時フィルタやスクリーンショット貼り付け (`⌘V`) に対応。 #ようこそ #メモ\n",
            ],
            .ko: [
                "all_notes": "전체",
                "pinned": "고정됨",
                "trash": "휴지통",
                "new_note": "새 메모",
                "search_notes": "메모 또는 #태그 검색…",
                "untitled": "제목 없는 메모",
                "empty_preview": "바로 기록하세요…",
                "no_notes": "아직 메모가 없습니다",
                "create_first": "새 메모 작성",
                "focus_mode": "집중 단일 페이지",
                "preview_md": "미리보기",
                "edit_md": "편집",
                "pin": "고정",
                "unpin": "고정 해제",
                "export_file": ".md / .txt 내보내기…",
                "open_file": "파일 열기…",
                "insert_image": "이미지 삽입…",
                "attachments_label": "첨부 이미지 (%d)",
                "move_trash": "휴지통으로 이동",
                "restore_note": "복원",
                "delete_forever": "영구 삭제",
                "empty_trash": "휴지통 비우기",
                "open_folder": "메모 폴더 열기",
                "words_chars": "%d자 · %d줄",
                "saved": "자동 저장됨",
                "theme_light": "아크틱 페이퍼",
                "theme_dark": "폴라 나이트",
                "theme_system": "시스템",
                "appearance": "화면 스타일",
                "language": "언어",
                "tags": "태그",
                "welcome_body": "# MemoCraft 시작하기\n\n열자마자 바로 기록하는 네이티브 경량 노트. `#태그` 필터와 스크린샷 붙여넣기(`⌘V`)를 지원합니다. #환영 #메모\n",
            ],
        ]
        return map[r]?[key] ?? map[.en]?[key] ?? key
    }
}

// MARK: - MemoCraft Original Arctic Desk Palette (Glacier Blue × Frost / Polar Night)

enum AppearancePref: String, CaseIterable, Identifiable {
    case system = "system"
    case light = "light"
    case dark = "dark"
    var id: String { rawValue }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

struct ArcticPalette {
    let isDark: Bool

    var deskBg: Color { isDark ? Color(hex: "#0F141F") : Color(hex: "#EDF1F7") }
    var headerBg: Color { isDark ? Color(hex: "#131926") : Color(hex: "#F4F7FB") }
    var cardBg: Color { isDark ? Color(hex: "#182032") : Color(hex: "#FFFFFF") }
    var sheetBg: Color { isDark ? Color(hex: "#161D2C") : Color(hex: "#FCFDFF") }
    var sheetNSBg: NSColor { isDark ? NSColor(hex: "#161D2C") : NSColor(hex: "#FCFDFF") }
    var textPrimary: Color { isDark ? Color(hex: "#EDF2F7") : Color(hex: "#1A202C") }
    var textNSPrimary: NSColor { isDark ? NSColor(hex: "#EDF2F7") : NSColor(hex: "#1A202C") }
    var textSecondary: Color { isDark ? Color(hex: "#8E9BB0") : Color(hex: "#64748B") }
    var border: Color { isDark ? Color.white.opacity(0.08) : Color(hex: "#CBD5E1").opacity(0.55) }
    var accent: Color { isDark ? Color(hex: "#4DA3FF") : Color(hex: "#2563EB") }
    var accentNS: NSColor { isDark ? NSColor(hex: "#4DA3FF") : NSColor(hex: "#2563EB") }
    var pillBg: Color { isDark ? Color.white.opacity(0.07) : Color(hex: "#E2E8F0").opacity(0.75) }
    var pillActiveBg: Color { isDark ? Color(hex: "#4DA3FF").opacity(0.22) : Color(hex: "#2563EB").opacity(0.13) }
    var cardSelectedBorder: Color { isDark ? Color(hex: "#4DA3FF").opacity(0.75) : Color(hex: "#2563EB").opacity(0.65) }
    var cardShadow: Color { isDark ? Color.black.opacity(0.32) : Color(hex: "#0F172A").opacity(0.06) }
}

extension NSColor {
    convenience init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        self.init(
            srgbRed: CGFloat((int >> 16) & 0xFF) / 255.0,
            green: CGFloat((int >> 8) & 0xFF) / 255.0,
            blue: CGFloat(int & 0xFF) / 255.0,
            alpha: 1.0
        )
    }
}

extension Color {
    init(hex: String) { self.init(NSColor(hex: hex)) }
}

// MARK: - Note Model & Plain-Markdown Disk Store (~/Documents/MemoCraft/)

struct MemoNote: Identifiable, Codable, Equatable {
    let id: UUID
    var content: String
    var createdAt: Date
    var updatedAt: Date
    var isPinned: Bool
    var isTrashed: Bool
    var filename: String
    var diskMtime: Date? = nil

    var title: String {
        let lines = content.components(separatedBy: .newlines)
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                return trimmed.replacingOccurrences(of: #"^#+\s*"#, with: "", options: .regularExpression)
            }
        }
        return ""
    }

    var snippet: String {
        let lines = content.components(separatedBy: .newlines)
        var skippedTitle = false
        var bodyLines: [String] = []
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty { continue }
            if !skippedTitle {
                skippedTitle = true
                continue
            }
            if trimmed.hasPrefix("![") { continue }
            bodyLines.append(trimmed)
            if bodyLines.count >= 2 { break }
        }
        return bodyLines.joined(separator: " ")
    }

    private static let fencedCodeRegex = try! NSRegularExpression(pattern: #"```[\s\S]*?```"#, options: [])
    private static let inlineCodeRegex = try! NSRegularExpression(pattern: #"`[^`\n]+`"#, options: [])
    private static let tagRegex = try! NSRegularExpression(pattern: #"(?:^|\s)#([\p{L}\p{N}_/\-]+)"#, options: [])
    private static let hexColorRegex = try! NSRegularExpression(pattern: #"^(?:[0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$"#, options: [])
    private static let pureDigitsRegex = try! NSRegularExpression(pattern: #"^\d+$"#, options: [])
    private static let imagePathRegex = try! NSRegularExpression(pattern: #"!\[[^\]]*\]\(([^)\n]+)\)"#, options: [])

    var tags: [String] {
        var stripped = content
        let fullRange = NSRange(location: 0, length: (stripped as NSString).length)
        stripped = Self.fencedCodeRegex.stringByReplacingMatches(in: stripped, range: fullRange, withTemplate: " ")
        let r2 = NSRange(location: 0, length: (stripped as NSString).length)
        stripped = Self.inlineCodeRegex.stringByReplacingMatches(in: stripped, range: r2, withTemplate: " ")

        let ns = stripped as NSString
        let matches = Self.tagRegex.matches(in: stripped, range: NSRange(location: 0, length: ns.length))
        var seen = Set<String>()
        var result: [String] = []
        for m in matches {
            let tag = ns.substring(with: m.range(at: 1))
            let tRange = NSRange(location: 0, length: (tag as NSString).length)
            if tag.isEmpty || seen.contains(tag) { continue }
            if Self.pureDigitsRegex.firstMatch(in: tag, range: tRange) != nil { continue }
            if Self.hexColorRegex.firstMatch(in: tag, range: tRange) != nil { continue }
            seen.insert(tag)
            result.append(tag)
        }
        return result
    }

    var imagePaths: [String] {
        let ns = content as NSString
        let matches = Self.imagePathRegex.matches(in: content, range: NSRange(location: 0, length: ns.length))
        var seen = Set<String>()
        var result: [String] = []
        for m in matches {
            var p = ns.substring(with: m.range(at: 1)).trimmingCharacters(in: .whitespaces)
            if p.hasPrefix("<") && p.hasSuffix(">") {
                p = String(p.dropFirst().dropLast())
            }
            if !p.isEmpty && !seen.contains(p) {
                seen.insert(p)
                result.append(p)
            }
        }
        return result
    }
}

struct NoteMetaIndex: Codable {
    var pinnedIds: Set<UUID>
    var trashedIds: Set<UUID>
}

enum NoteScope: Hashable {
    case all
    case pinned
    case trash
    case tag(String)
}

@MainActor
final class MemoStore: ObservableObject {
    static let shared = MemoStore()

    @Published var notes: [MemoNote] = []
    @Published var selectedNoteId: UUID? {
        didSet {
            if let prev = oldValue, prev != selectedNoteId {
                flushSave(for: prev)
            }
            syncSaveError()
        }
    }
    @Published var filter: NoteScope = .all {
        didSet { reconcileSelection() }
    }
    @Published var searchQuery: String = "" {
        didSet { reconcileSelection() }
    }
    @Published var focusMode: Bool = false
    @Published var previewMode: Bool = false
    @Published var showTagDrawer: Bool = false
    @Published var fontSize: CGFloat = 15.5
    @Published var saveError: String?
    @Published private(set) var dirtyNoteIds: Set<UUID> = []
    @Published private(set) var saveErrors: [UUID: String] = [:]
    @Published var language: AppLang {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: "memocraft.lang") }
    }
    @Published var appearance: AppearancePref {
        didSet { UserDefaults.standard.set(appearance.rawValue, forKey: "memocraft.appearance") }
    }

    let notesDir: URL
    let attachmentsDir: URL
    private let metaURL: URL
    private var saveWorkItems: [UUID: DispatchWorkItem] = [:]
    private let thumbCache: NSCache<NSString, NSImage> = {
        let c = NSCache<NSString, NSImage>()
        c.countLimit = 80
        return c
    }()

    var str: Str { Str(lang: language) }

    init(customDir: URL? = nil) {
        let savedLang = UserDefaults.standard.string(forKey: "memocraft.lang") ?? "auto"
        let initLang = AppLang(rawValue: savedLang) ?? .auto
        self.language = initLang

        let savedApp = UserDefaults.standard.string(forKey: "memocraft.appearance") ?? "system"
        self.appearance = AppearancePref(rawValue: savedApp) ?? .system

        let dir = customDir ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Documents/MemoCraft")
        self.notesDir = dir
        self.attachmentsDir = dir.appendingPathComponent("attachments")
        self.metaURL = dir.appendingPathComponent(".memocraft-meta.json")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try? FileManager.default.createDirectory(at: attachmentsDir, withIntermediateDirectories: true)
        loadFromDisk()
    }

    func loadFromDisk() {
        let meta = loadMeta()
        var loaded: [MemoNote] = []

        if let files = try? FileManager.default.contentsOfDirectory(at: notesDir, includingPropertiesForKeys: [.contentModificationDateKey, .creationDateKey]) {
            for url in files where (url.pathExtension.lowercased() == "md" || url.pathExtension.lowercased() == "txt") && !url.lastPathComponent.hasPrefix(".") {
                guard let content = try? String(contentsOf: url, encoding: .utf8) else { continue }
                let vals = try? url.resourceValues(forKeys: [.contentModificationDateKey, .creationDateKey])
                let attrs = try? FileManager.default.attributesOfItem(atPath: url.path)
                let mtime = (attrs?[.modificationDate] as? Date) ?? vals?.contentModificationDate
                let stem = url.deletingPathExtension().lastPathComponent
                let id = UUID(uuidString: stem) ?? deterministicUUID(from: url.lastPathComponent)
                loaded.append(MemoNote(
                    id: id,
                    content: content,
                    createdAt: vals?.creationDate ?? Date(),
                    updatedAt: mtime ?? Date(),
                    isPinned: meta.pinnedIds.contains(id),
                    isTrashed: meta.trashedIds.contains(id),
                    filename: url.lastPathComponent,
                    diskMtime: mtime
                ))
            }
        }

        if loaded.isEmpty {
            let welcome = createNewNote(initialContent: str.t("welcome_body"), pin: true)
            selectedNoteId = welcome.id
        } else {
            notes = sortNotes(loaded)
            if selectedNoteId == nil || !notes.contains(where: { $0.id == selectedNoteId }) {
                selectedNoteId = filteredNotes.first?.id ?? notes.first?.id
            }
        }
    }

    private func deterministicUUID(from name: String) -> UUID {
        let digest = Array(SHA256.hash(data: Data(name.utf8)))
        var b = Array(digest.prefix(16))
        b[6] = (b[6] & 0x0F) | 0x50
        b[8] = (b[8] & 0x3F) | 0x80
        return UUID(uuid: (b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7],
                           b[8], b[9], b[10], b[11], b[12], b[13], b[14], b[15]))
    }

    func reconcileSelection() {
        if case .tag(let t) = filter {
            if !allTags.contains(where: { $0.tag == t }) && filteredNotes.isEmpty {
                filter = .all
                return
            }
        }
        let visible = filteredNotes
        if let sel = selectedNoteId, visible.contains(where: { $0.id == sel }) {
            return
        }
        selectedNoteId = visible.first?.id
    }

    private func loadMeta() -> NoteMetaIndex {
        guard let data = try? Data(contentsOf: metaURL),
              let meta = try? JSONDecoder().decode(NoteMetaIndex.self, from: data) else {
            return NoteMetaIndex(pinnedIds: [], trashedIds: [])
        }
        return meta
    }

    private func saveMeta() {
        let meta = NoteMetaIndex(
            pinnedIds: Set(notes.filter(\.isPinned).map(\.id)),
            trashedIds: Set(notes.filter(\.isTrashed).map(\.id))
        )
        if let data = try? JSONEncoder().encode(meta) {
            try? data.write(to: metaURL, options: .atomic)
        }
    }

    private func sortNotes(_ list: [MemoNote]) -> [MemoNote] {
        list.sorted {
            if $0.isPinned != $1.isPinned { return $0.isPinned }
            return $0.updatedAt > $1.updatedAt
        }
    }

    var allTags: [(tag: String, count: Int)] {
        var counts: [String: Int] = [:]
        for note in notes where !note.isTrashed {
            for t in note.tags {
                counts[t, default: 0] += 1
            }
        }
        return counts.map { ($0.key, $0.value) }.sorted {
            if $0.count != $1.count { return $0.count > $1.count }
            return $0.tag.localizedCaseInsensitiveCompare($1.tag) == .orderedAscending
        }
    }

    var filteredNotes: [MemoNote] {
        let base: [MemoNote] = notes.filter { note in
            switch filter {
            case .all: return !note.isTrashed
            case .pinned: return !note.isTrashed && note.isPinned
            case .trash: return note.isTrashed
            case .tag(let tag): return !note.isTrashed && note.tags.contains(tag)
            }
        }
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        let searched = q.isEmpty ? base : base.filter {
            $0.content.localizedCaseInsensitiveContains(q)
        }
        return sortNotes(searched)
    }

    var activeNoteIndex: Int? {
        guard let id = selectedNoteId else { return nil }
        return notes.firstIndex(where: { $0.id == id })
    }

    @discardableResult
    func createNewNote(initialContent: String = "", pin: Bool = false) -> MemoNote {
        let id = UUID()
        let now = Date()
        let note = MemoNote(
            id: id,
            content: initialContent,
            createdAt: now,
            updatedAt: now,
            isPinned: pin,
            isTrashed: false,
            filename: "\(id.uuidString).md",
            diskMtime: nil
        )
        notes.insert(note, at: 0)
        notes = sortNotes(notes)
        dirtyNoteIds.insert(id)
        if case .trash = filter { filter = .all }
        selectedNoteId = id
        previewMode = false
        writeNoteToDisk(noteId: id)
        saveMeta()
        return notes.first(where: { $0.id == id }) ?? note
    }

    func updateContent(for id: UUID, newContent: String) {
        guard let idx = notes.firstIndex(where: { $0.id == id }) else { return }
        if notes[idx].content == newContent { return }
        notes[idx].content = newContent
        notes[idx].updatedAt = Date()
        dirtyNoteIds.insert(id)

        saveWorkItems[id]?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.saveWorkItems.removeValue(forKey: id)
            self?.writeNoteToDisk(noteId: id)
        }
        saveWorkItems[id] = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25, execute: work)
    }

    func flushSave(for id: UUID) {
        saveWorkItems[id]?.cancel()
        saveWorkItems.removeValue(forKey: id)
        guard dirtyNoteIds.contains(id) else { return }
        writeNoteToDisk(noteId: id)
    }

    func flushAll() {
        let pendingIds = Array(saveWorkItems.keys)
        for id in pendingIds {
            flushSave(for: id)
        }
        for id in Array(dirtyNoteIds) {
            flushSave(for: id)
        }
    }

    private func syncSaveError() {
        if let sel = selectedNoteId, let err = saveErrors[sel] {
            saveError = err
        } else {
            saveError = saveErrors.values.first
        }
    }

    private func makeConflictBackupURL(for url: URL) -> URL {
        let stem = url.deletingPathExtension().lastPathComponent
        let ext = url.pathExtension.isEmpty ? "md" : url.pathExtension
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let ts = formatter.string(from: Date())
        var candidate = notesDir.appendingPathComponent("\(stem).conflict-\(ts).\(ext)")
        var seq = 1
        while FileManager.default.fileExists(atPath: candidate.path) {
            candidate = notesDir.appendingPathComponent("\(stem).conflict-\(ts)-\(seq).\(ext)")
            seq += 1
        }
        return candidate
    }

    private func writeNoteToDisk(noteId id: UUID) {
        guard dirtyNoteIds.contains(id),
              let idx = notes.firstIndex(where: { $0.id == id }) else { return }
        let note = notes[idx]
        let url = notesDir.appendingPathComponent(note.filename)
        do {
            if FileManager.default.fileExists(atPath: url.path) {
                let attrs = try FileManager.default.attributesOfItem(atPath: url.path)
                let currentMtime = attrs[.modificationDate] as? Date
                let isExternallyModified: Bool = {
                    if let recorded = note.diskMtime, let onDisk = currentMtime {
                        return onDisk != recorded
                    }
                    return note.diskMtime == nil
                }()
                if isExternallyModified {
                    let diskContent = try? String(contentsOf: url, encoding: .utf8)
                    if diskContent != note.content {
                        let backupURL = makeConflictBackupURL(for: url)
                        try FileManager.default.copyItem(at: url, to: backupURL)
                    }
                }
            }

            try note.content.write(to: url, atomically: true, encoding: .utf8)
            let newAttrs = try? FileManager.default.attributesOfItem(atPath: url.path)
            if let freshIdx = notes.firstIndex(where: { $0.id == id }) {
                notes[freshIdx].diskMtime = (newAttrs?[.modificationDate] as? Date) ?? Date()
            }
            dirtyNoteIds.remove(id)
            saveErrors.removeValue(forKey: id)
            syncSaveError()
        } catch {
            saveErrors[id] = error.localizedDescription
            syncSaveError()
        }
    }

    func togglePin(_ id: UUID) {
        guard let idx = notes.firstIndex(where: { $0.id == id }) else { return }
        notes[idx].isPinned.toggle()
        notes = sortNotes(notes)
        saveMeta()
    }

    func moveToTrash(_ id: UUID) {
        flushSave(for: id)
        guard let idx = notes.firstIndex(where: { $0.id == id }) else { return }
        notes[idx].isTrashed = true
        notes[idx].isPinned = false
        saveMeta()
        reconcileSelection()
    }

    func restoreFromTrash(_ id: UUID) {
        guard let idx = notes.firstIndex(where: { $0.id == id }) else { return }
        notes[idx].isTrashed = false
        saveMeta()
        reconcileSelection()
    }

    private func cleanupOrphanAttachments(removedNotes: [MemoNote]) {
        let remainingRefs = Set(notes.flatMap(\.imagePaths))
        let candidates = Set(removedNotes.flatMap(\.imagePaths)).subtracting(remainingRefs)
        for rel in candidates {
            guard let url = resolveSafeAttachmentURL(rel) else { continue }
            if FileManager.default.fileExists(atPath: url.path) {
                try? FileManager.default.trashItem(at: url, resultingItemURL: nil)
            }
        }
    }

    func deletePermanently(_ id: UUID) {
        saveWorkItems[id]?.cancel()
        saveWorkItems.removeValue(forKey: id)
        guard let idx = notes.firstIndex(where: { $0.id == id }) else { return }
        let note = notes[idx]
        let url = notesDir.appendingPathComponent(note.filename)
        if FileManager.default.fileExists(atPath: url.path) {
            do {
                try FileManager.default.trashItem(at: url, resultingItemURL: nil)
            } catch {
                saveErrors[id] = error.localizedDescription
                syncSaveError()
                return
            }
        }
        notes.remove(at: idx)
        dirtyNoteIds.remove(id)
        saveErrors.removeValue(forKey: id)
        cleanupOrphanAttachments(removedNotes: [note])
        saveMeta()
        reconcileSelection()
        syncSaveError()
    }

    func emptyTrash() {
        flushAll()
        let trashed = notes.filter(\.isTrashed)
        var removedNotes: [MemoNote] = []
        var removedIds = Set<UUID>()
        for n in trashed {
            let url = notesDir.appendingPathComponent(n.filename)
            if FileManager.default.fileExists(atPath: url.path) {
                do {
                    try FileManager.default.trashItem(at: url, resultingItemURL: nil)
                } catch {
                    saveErrors[n.id] = error.localizedDescription
                    continue
                }
            }
            removedNotes.append(n)
            removedIds.insert(n.id)
            dirtyNoteIds.remove(n.id)
            saveErrors.removeValue(forKey: n.id)
            saveWorkItems[n.id]?.cancel()
            saveWorkItems.removeValue(forKey: n.id)
        }
        if !removedIds.isEmpty {
            notes.removeAll { removedIds.contains($0.id) }
            cleanupOrphanAttachments(removedNotes: removedNotes)
            saveMeta()
            reconcileSelection()
        }
        syncSaveError()
    }

    func openExternalFile() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.plainText, UTType(filenameExtension: "md") ?? .plainText]
        panel.allowsMultipleSelection = false
        if panel.runModal() == .OK, let url = panel.url {
            var enc: String.Encoding = .utf8
            if let text = (try? String(contentsOf: url, encoding: .utf8)) ?? (try? String(contentsOf: url, usedEncoding: &enc)) {
                createNewNote(initialContent: text)
            }
        }
    }

    func exportActiveNote() {
        flushAll()
        guard let idx = activeNoteIndex else { return }
        let note = notes[idx]
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText, .plainText]
        let invalidChars = CharacterSet(charactersIn: "/:\\*?\"<>|\n\r")
        var safeTitle = (note.title.isEmpty ? "Untitled" : note.title)
            .components(separatedBy: invalidChars).joined(separator: "-")
            .trimmingCharacters(in: CharacterSet(charactersIn: ". "))
        if safeTitle.isEmpty { safeTitle = "Untitled" }
        if safeTitle.count > 80 { safeTitle = String(safeTitle.prefix(80)) }
        panel.nameFieldStringValue = "\(safeTitle).md"
        if panel.runModal() == .OK, let url = panel.url {
            try? note.content.write(to: url, atomically: true, encoding: .utf8)
        }
    }

    func revealNotesFolder() {
        NSWorkspace.shared.open(notesDir)
    }

    func resolveImageURL(_ relPath: String) -> URL {
        if relPath.hasPrefix("/") { return URL(fileURLWithPath: relPath).resolvingSymlinksInPath().standardizedFileURL }
        return notesDir.appendingPathComponent(relPath).resolvingSymlinksInPath().standardizedFileURL
    }

    private func isSymbolicLink(at url: URL) -> Bool {
        guard let attrs = try? FileManager.default.attributesOfItem(atPath: url.path),
              let type = attrs[.type] as? FileAttributeType else {
            return false
        }
        return type == .typeSymbolicLink
    }

    /// Strict sandboxed image URL resolver that prevents `../` traversal outside `notesDir`, symlinks, or remote URLs.
    func resolveSafeImageURL(_ relPath: String) -> URL? {
        let lower = relPath.lowercased()
        if relPath.isEmpty || relPath.hasPrefix("/") || lower.hasPrefix("http://") || lower.hasPrefix("https://") || lower.hasPrefix("file://") {
            return nil
        }
        let candidate = notesDir.appendingPathComponent(relPath)
        if isSymbolicLink(at: candidate) { return nil }
        let resolved = candidate.resolvingSymlinksInPath().standardizedFileURL
        let base = notesDir.resolvingSymlinksInPath().standardizedFileURL.path
        guard resolved.path.hasPrefix(base + "/") else { return nil }
        return resolved
    }

    /// Strict attachment resolver for orphan cleanup: must be a pure single-level regular file inside a non-symlink `<notesDir>/attachments/`.
    func resolveSafeAttachmentURL(_ relPath: String) -> URL? {
        guard relPath.hasPrefix("attachments/") else { return nil }
        let filename = String(relPath.dropFirst("attachments/".count))
        guard !filename.isEmpty,
              !filename.contains("/"),
              !filename.contains("\\"),
              filename != ".",
              filename != "..",
              !filename.hasPrefix(".") else {
            return nil
        }
        // Reject if the attachments directory itself is a symlink.
        if isSymbolicLink(at: attachmentsDir) { return nil }
        let candidate = notesDir.appendingPathComponent(relPath)
        if isSymbolicLink(at: candidate) { return nil }
        let resolved = candidate.resolvingSymlinksInPath().standardizedFileURL
        let attBase = attachmentsDir.resolvingSymlinksInPath().standardizedFileURL.path
        guard resolved.path.hasPrefix(attBase + "/"),
              resolved.deletingLastPathComponent().path == attBase else {
            return nil
        }
        // Only allow deleting regular files, never directories or special nodes.
        if let attrs = try? FileManager.default.attributesOfItem(atPath: resolved.path),
           let ftype = attrs[.type] as? FileAttributeType,
           ftype != .typeRegular {
            return nil
        }
        return resolved
    }

    func cachedThumbnail(for relPath: String, maxPixel: Int = 240) -> NSImage? {
        let key = "\(relPath)#\(maxPixel)" as NSString
        if let hit = thumbCache.object(forKey: key) { return hit }
        guard let url = resolveSafeImageURL(relPath),
              let src = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let opts: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel,
        ]
        guard let cg = CGImageSourceCreateThumbnailAtIndex(src, 0, opts as CFDictionary) else { return nil }
        let img = NSImage(cgImage: cg, size: NSSize(width: cg.width, height: cg.height))
        thumbCache.setObject(img, forKey: key)
        return img
    }

    nonisolated static func extractCGImage(from image: NSImage, maxPixel: Int = 4096) -> CGImage? {
        if let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) {
            return cg
        }
        let size = image.size
        guard size.width > 0, size.height > 0 else { return nil }
        let maxDim = max(size.width, size.height)
        let scale = maxDim > CGFloat(maxPixel) ? CGFloat(maxPixel) / maxDim : 1.0
        let w = max(1, Int((size.width * scale).rounded()))
        let h = max(1, Int((size.height * scale).rounded()))
        guard let ctx = CGContext(
            data: nil,
            width: w,
            height: h,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
        image.draw(in: NSRect(x: 0, y: 0, width: w, height: h), from: .zero, operation: .copy, fraction: 1.0)
        NSGraphicsContext.restoreGraphicsState()
        return ctx.makeImage()
    }

    nonisolated static func resizeAndEncodePNG(cgImage: CGImage, maxPixel: Int = 4096) -> Data? {
        let w = cgImage.width
        let h = cgImage.height
        guard w > 0, h > 0 else { return nil }
        let targetCG: CGImage
        let maxDim = max(w, h)
        if maxDim > maxPixel {
            let scale = CGFloat(maxPixel) / CGFloat(maxDim)
            let nw = max(1, Int((CGFloat(w) * scale).rounded()))
            let nh = max(1, Int((CGFloat(h) * scale).rounded()))
            let cs = (cgImage.colorSpace?.model == .rgb ? cgImage.colorSpace : nil) ?? CGColorSpaceCreateDeviceRGB()
            guard let ctx = CGContext(
                data: nil,
                width: nw,
                height: nh,
                bitsPerComponent: 8,
                bytesPerRow: 0,
                space: cs,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return nil }
            ctx.interpolationQuality = .high
            ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: nw, height: nh))
            guard let scaled = ctx.makeImage() else { return nil }
            targetCG = scaled
        } else {
            targetCG = cgImage
        }
        let out = NSMutableData()
        guard let dest = CGImageDestinationCreateWithData(out as CFMutableData, UTType.png.identifier as CFString, 1, nil) else {
            return nil
        }
        CGImageDestinationAddImage(dest, targetCG, nil)
        guard CGImageDestinationFinalize(dest) else { return nil }
        return out as Data
    }

    nonisolated static func downscaleAndEncodePNG(imageData: Data, maxPixel: Int = 4096) -> Data? {
        guard let src = CGImageSourceCreateWithData(imageData as CFData, nil) else { return nil }
        let props = CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [CFString: Any]
        let pw = (props?[kCGImagePropertyPixelWidth] as? NSNumber)?.intValue ?? 0
        let ph = (props?[kCGImagePropertyPixelHeight] as? NSNumber)?.intValue ?? 0
        let cg: CGImage?
        if max(pw, ph) > maxPixel {
            let opts: [CFString: Any] = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: maxPixel,
            ]
            cg = CGImageSourceCreateThumbnailAtIndex(src, 0, opts as CFDictionary)
        } else {
            cg = CGImageSourceCreateImageAtIndex(src, 0, nil)
        }
        guard let validCG = cg else { return nil }
        return resizeAndEncodePNG(cgImage: validCG, maxPixel: maxPixel)
    }

    nonisolated private static func writePNGData(_ pngData: Data, toAttachmentsDir attDir: URL) -> String? {
        try? FileManager.default.createDirectory(at: attDir, withIntermediateDirectories: true)
        let name = "img-\(UUID().uuidString.lowercased()).png"
        let dest = attDir.appendingPathComponent(name)
        do {
            try pngData.write(to: dest, options: .atomic)
            return "attachments/\(name)"
        } catch {
            return nil
        }
    }

    func saveImageAttachment(_ image: NSImage, maxPixel: Int = 4096) -> String? {
        guard let cg = Self.extractCGImage(from: image, maxPixel: maxPixel),
              let pngData = Self.resizeAndEncodePNG(cgImage: cg, maxPixel: maxPixel) else {
            return nil
        }
        return Self.writePNGData(pngData, toAttachmentsDir: attachmentsDir)
    }

    func saveImageAttachmentAsync(_ image: NSImage, maxPixel: Int = 4096, completion: @escaping @MainActor (String?) -> Void) {
        guard let cg = Self.extractCGImage(from: image, maxPixel: maxPixel) else {
            completion(nil)
            return
        }
        let attDir = attachmentsDir
        DispatchQueue.global(qos: .userInitiated).async {
            let rel = Self.resizeAndEncodePNG(cgImage: cg, maxPixel: maxPixel)
                .flatMap { Self.writePNGData($0, toAttachmentsDir: attDir) }
            DispatchQueue.main.async {
                completion(rel)
            }
        }
    }

    func saveImageDataAsync(_ data: Data, maxPixel: Int = 4096, completion: @escaping @MainActor (String?) -> Void) {
        let attDir = attachmentsDir
        DispatchQueue.global(qos: .userInitiated).async {
            let rel = Self.downscaleAndEncodePNG(imageData: data, maxPixel: maxPixel)
                .flatMap { Self.writePNGData($0, toAttachmentsDir: attDir) }
            DispatchQueue.main.async {
                completion(rel)
            }
        }
    }

    func saveImageAttachment(from fileURL: URL) -> String? {
        guard let img = NSImage(contentsOf: fileURL) else { return nil }
        let ext = fileURL.pathExtension.lowercased()
        let allowedDirect = ["png", "jpg", "jpeg", "webp", "gif"]
        try? FileManager.default.createDirectory(at: attachmentsDir, withIntermediateDirectories: true)
        if allowedDirect.contains(ext) {
            let name = "img-\(UUID().uuidString.lowercased()).\(ext)"
            let dest = attachmentsDir.appendingPathComponent(name)
            if (try? FileManager.default.copyItem(at: fileURL, to: dest)) != nil {
                return "attachments/\(name)"
            }
        }
        return saveImageAttachment(img)
    }

    func appendImageMarkdown(relPath: String, to noteId: UUID) {
        guard let idx = notes.firstIndex(where: { $0.id == noteId }) else { return }
        let current = notes[idx].content
        let prefix = current.isEmpty || current.hasSuffix("\n") ? "" : "\n"
        let updated = current + "\(prefix)![image](\(relPath))\n"
        updateContent(for: noteId, newContent: updated)
        flushSave(for: noteId)
    }

    func appendImageMarkdownToActiveNote(relPath: String) {
        guard let idx = activeNoteIndex else { return }
        appendImageMarkdown(relPath: relPath, to: notes[idx].id)
    }

    func pickAndInsertImage() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.png, .jpeg, .webP, .gif, .heic, .tiff]
        panel.allowsMultipleSelection = true
        if panel.runModal() == .OK {
            for url in panel.urls {
                if let rel = saveImageAttachment(from: url) {
                    appendImageMarkdownToActiveNote(relPath: rel)
                }
            }
        }
    }
}

// MARK: - Native NSTextView with Clipboard Paste & Drag-and-Drop Image Support

final class MemoNSTextView: NSTextView {
    var activeNoteId: UUID?
    var onPasteImageAsync: ((NSImage, @escaping @MainActor (String?) -> Void) -> Void)?
    var onPasteImageDataAsync: ((Data, @escaping @MainActor (String?) -> Void) -> Void)?
    var onDropImageFile: ((URL) -> String?)?
    var onFallbackAppendToNote: ((UUID, String) -> Void)?

    override func paste(_ sender: Any?) {
        let pb = NSPasteboard.general
        if let urls = pb.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL] {
            var inserted = false
            for url in urls where isImageFile(url) {
                if let rel = onDropImageFile?(url) {
                    insertImageMarkdown(rel)
                    inserted = true
                }
            }
            if inserted { return }
        }
        // Handle direct clipboard image data asynchronously on background queue with 4096px downscaling
        let expectedNoteId = activeNoteId
        if let rawData = pb.data(forType: .png) ?? pb.data(forType: .tiff),
           let onPasteImageDataAsync = onPasteImageDataAsync {
            onPasteImageDataAsync(rawData) { [weak self] rel in
                guard let self = self, let rel = rel else { return }
                if let expected = expectedNoteId, self.activeNoteId != expected {
                    self.onFallbackAppendToNote?(expected, rel)
                } else {
                    self.insertImageMarkdown(rel)
                }
            }
            return
        }
        let hasExplicitImageData = pb.data(forType: .png) != nil || pb.data(forType: .tiff) != nil
        if hasExplicitImageData,
           let images = pb.readObjects(forClasses: [NSImage.self], options: nil) as? [NSImage],
           let img = images.first,
           let onPasteImageAsync = onPasteImageAsync {
            onPasteImageAsync(img) { [weak self] rel in
                guard let self = self, let rel = rel else { return }
                if let expected = expectedNoteId, self.activeNoteId != expected {
                    self.onFallbackAppendToNote?(expected, rel)
                } else {
                    self.insertImageMarkdown(rel)
                }
            }
            return
        }
        super.paste(sender)
    }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        let pb = sender.draggingPasteboard
        if let urls = pb.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL] {
            var inserted = false
            for url in urls where isImageFile(url) {
                if let rel = onDropImageFile?(url) {
                    insertImageMarkdown(rel)
                    inserted = true
                }
            }
            if inserted { return true }
        }
        let expectedNoteId = activeNoteId
        if let images = pb.readObjects(forClasses: [NSImage.self], options: nil) as? [NSImage],
           let img = images.first,
           let onPasteImageAsync = onPasteImageAsync {
            onPasteImageAsync(img) { [weak self] rel in
                guard let self = self, let rel = rel else { return }
                if let expected = expectedNoteId, self.activeNoteId != expected {
                    self.onFallbackAppendToNote?(expected, rel)
                } else {
                    self.insertImageMarkdown(rel)
                }
            }
            return true
        }
        return super.performDragOperation(sender)
    }

    private func isImageFile(_ url: URL) -> Bool {
        let ext = url.pathExtension.lowercased()
        return ["png", "jpg", "jpeg", "webp", "gif", "heic", "tiff", "bmp"].contains(ext)
    }

    private func insertImageMarkdown(_ relPath: String) {
        let md = "\n![image](\(relPath))\n"
        insertText(md, replacementRange: selectedRange())
    }
}

struct MemoSheetEditor: NSViewRepresentable {
    var noteId: UUID
    @Binding var text: String
    var fontSize: CGFloat
    var palette: ArcticPalette
    var onSavePastedImageAsync: (NSImage, @escaping @MainActor (String?) -> Void) -> Void
    var onSavePastedImageDataAsync: (Data, @escaping @MainActor (String?) -> Void) -> Void
    var onSaveDroppedFile: (URL) -> String?
    var onFallbackAppendToNote: (UUID, String) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> NSScrollView {
        let scroll = NSScrollView()
        scroll.hasVerticalScroller = true
        scroll.hasHorizontalScroller = false
        scroll.drawsBackground = true
        scroll.backgroundColor = palette.sheetNSBg
        scroll.autohidesScrollers = true
        scroll.borderType = .noBorder

        let tv = MemoNSTextView()
        tv.isEditable = true
        tv.isSelectable = true
        tv.isRichText = false
        tv.allowsUndo = true
        tv.usesFindBar = true
        tv.isAutomaticQuoteSubstitutionEnabled = false
        tv.isAutomaticDashSubstitutionEnabled = false
        tv.isAutomaticTextReplacementEnabled = false
        tv.drawsBackground = true
        tv.backgroundColor = palette.sheetNSBg
        tv.insertionPointColor = palette.accentNS
        tv.textContainerInset = NSSize(width: 40, height: 32)
        tv.isVerticallyResizable = true
        tv.isHorizontallyResizable = false
        tv.autoresizingMask = [.width]
        tv.textContainer?.widthTracksTextView = true
        tv.registerForDraggedTypes([.fileURL, .png, .tiff])
        tv.activeNoteId = noteId
        tv.onPasteImageAsync = onSavePastedImageAsync
        tv.onPasteImageDataAsync = onSavePastedImageDataAsync
        tv.onDropImageFile = onSaveDroppedFile
        tv.onFallbackAppendToNote = onFallbackAppendToNote
        tv.delegate = context.coordinator

        context.coordinator.activeNoteId = noteId
        context.coordinator.lastFontSize = fontSize
        context.coordinator.lastIsDark = palette.isDark
        applyTypingStyle(to: tv, restyleAll: true)
        tv.string = text
        scroll.documentView = tv
        return scroll
    }

    func updateNSView(_ scroll: NSScrollView, context: Context) {
        let coord = context.coordinator
        coord.parent = self
        scroll.backgroundColor = palette.sheetNSBg
        guard let tv = scroll.documentView as? MemoNSTextView else { return }
        tv.backgroundColor = palette.sheetNSBg
        tv.insertionPointColor = palette.accentNS
        tv.activeNoteId = noteId
        tv.onPasteImageAsync = onSavePastedImageAsync
        tv.onPasteImageDataAsync = onSavePastedImageDataAsync
        tv.onDropImageFile = onSaveDroppedFile
        tv.onFallbackAppendToNote = onFallbackAppendToNote

        let noteChanged = coord.activeNoteId != noteId
        let styleChanged = coord.lastFontSize != fontSize || coord.lastIsDark != palette.isDark

        if noteChanged {
            // Discard any uncommitted IME markedText before switching notes so old note never overwrites new note
            coord.isSwitchingNote = true
            tv.inputContext?.discardMarkedText()
            tv.unmarkText()
            coord.activeNoteId = noteId
            tv.string = text
            tv.undoManager?.removeAllActions()
            tv.setSelectedRange(NSRange(location: 0, length: 0))
            tv.scrollToBeginningOfDocument(nil)
            applyTypingStyle(to: tv, restyleAll: true)
            coord.lastFontSize = fontSize
            coord.lastIsDark = palette.isDark
            coord.isSwitchingNote = false
            return
        }

        if styleChanged {
            coord.lastFontSize = fontSize
            coord.lastIsDark = palette.isDark
            applyTypingStyle(to: tv, restyleAll: true)
        }

        if tv.string != text && !tv.hasMarkedText() {
            let savedRanges = tv.selectedRanges
            tv.string = text
            let maxLen = (text as NSString).length
            let clamped = savedRanges.compactMap { v -> NSValue? in
                let r = v.rangeValue
                let loc = min(r.location, maxLen)
                let len = min(r.length, maxLen - loc)
                return NSValue(range: NSRange(location: loc, length: len))
            }
            if !clamped.isEmpty { tv.selectedRanges = clamped }
        }
    }

    private func applyTypingStyle(to tv: NSTextView, restyleAll: Bool) {
        let para = NSMutableParagraphStyle()
        para.lineHeightMultiple = 1.58
        para.paragraphSpacing = 6

        let font = NSFont.systemFont(ofSize: fontSize, weight: .regular)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: palette.textNSPrimary,
            .paragraphStyle: para,
        ]
        tv.typingAttributes = attrs
        if restyleAll, let storage = tv.textStorage, storage.length > 0 && !tv.hasMarkedText() {
            storage.addAttributes(attrs, range: NSRange(location: 0, length: storage.length))
        }
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: MemoSheetEditor
        var activeNoteId: UUID?
        var lastFontSize: CGFloat = 0
        var lastIsDark: Bool = false
        var isSwitchingNote: Bool = false

        init(_ parent: MemoSheetEditor) { self.parent = parent }

        func textDidChange(_ notification: Notification) {
            guard !isSwitchingNote, let tv = notification.object as? NSTextView, !tv.hasMarkedText() else { return }
            parent.text = tv.string
        }
    }
}

// MARK: - Original Arctic Desk Layout (Top Tag Pill Bar + 2-Pane Floating Sheet)

struct MemoCraftRootView: View {
    @ObservedObject var store: MemoStore
    @Environment(\.colorScheme) private var envScheme

    private var palette: ArcticPalette {
        let isDark: Bool = {
            switch store.appearance {
            case .dark: return true
            case .light: return false
            case .system: return envScheme == .dark
            }
        }()
        return ArcticPalette(isDark: isDark)
    }

    private var L: Str { store.str }

    var body: some View {
        VStack(spacing: 0) {
            if !store.focusMode {
                topCommandDeck
                Rectangle().fill(palette.border).frame(height: 1)
            }

            HStack(spacing: 0) {
                if !store.focusMode {
                    cardFeedPane
                        .frame(width: 286)
                        .background(palette.deskBg)
                }

                // Floating paper sheet canvas
                floatingSheetPane
                    .padding(store.focusMode ? 0 : 14)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(palette.deskBg)
            }
        }
        .preferredColorScheme(store.appearance.colorScheme)
        .frame(minWidth: store.focusMode ? 540 : 920, minHeight: 620)
    }

    // MARK: Top Command Deck (Clean 3-Scope Segmented Control + Compact Search & Actions)
    private var topCommandDeck: some View {
        HStack(spacing: 14) {
            // Brand mark
            HStack(spacing: 8) {
                if let icnsURL = Bundle.main.url(forResource: "MemoCraft", withExtension: "icns"),
                   let img = NSImage(contentsOf: icnsURL) {
                    Image(nsImage: img)
                        .resizable()
                        .frame(width: 24, height: 24)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                } else {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(palette.accent)
                        .frame(width: 22, height: 22)
                }
                Text("MemoCraft")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(palette.textPrimary)
            }

            // Clean segmented core scopes (All / Pinned / Trash) — no sprawling tag pills in the header!
            HStack(spacing: 2) {
                segmentedScopeBtn(L.t("all_notes"), icon: "tray.full", count: store.notes.filter { !$0.isTrashed }.count, target: .all)
                segmentedScopeBtn(L.t("pinned"), icon: "pin.fill", count: store.notes.filter { !$0.isTrashed && $0.isPinned }.count, target: .pinned)
                segmentedScopeBtn(L.t("trash"), icon: "trash", count: store.notes.filter(\.isTrashed).count, target: .trash)
            }
            .padding(3)
            .background(palette.pillBg)
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

            // Active #tag filter chip (only appears when filtering by a tag, with one-click clear)
            if case .tag(let activeTag) = store.filter {
                HStack(spacing: 5) {
                    Image(systemName: "number")
                        .font(.system(size: 10, weight: .bold))
                    Text(activeTag)
                        .font(.system(size: 12, weight: .semibold))
                        .lineLimit(1)
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) { store.filter = .all }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 11))
                            .opacity(0.75)
                    }
                    .buttonStyle(.plain)
                }
                .foregroundColor(palette.accent)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(palette.pillActiveBg)
                .clipShape(Capsule())
            }

            Spacer(minLength: 10)

            // Search field with clear button
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 11))
                    .foregroundColor(palette.textSecondary)
                TextField(L.t("search_notes"), text: $store.searchQuery)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12))
                if !store.searchQuery.isEmpty {
                    Button {
                        store.searchQuery = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 11))
                            .foregroundColor(palette.textSecondary.opacity(0.7))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5.5)
            .frame(width: 196)
            .background(palette.pillBg)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            // Primary New Note button
            Button {
                store.createNewNote()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "plus")
                        .font(.system(size: 11, weight: .bold))
                    Text(L.t("new_note"))
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(palette.accent)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(.plain)
            .help(L.t("new_note") + " (⌘N)")

            // Theme & Language compact menu
            Menu {
                Section(L.t("appearance")) {
                    Picker("", selection: $store.appearance) {
                        Text(L.t("theme_system")).tag(AppearancePref.system)
                        Text(L.t("theme_light")).tag(AppearancePref.light)
                        Text(L.t("theme_dark")).tag(AppearancePref.dark)
                    }
                }
                Section(L.t("language")) {
                    Picker("", selection: $store.language) {
                        ForEach(AppLang.allCases) { lang in
                            Text(lang.label).tag(lang)
                        }
                    }
                }
                Divider()
                Button(L.t("open_file")) { store.openExternalFile() }
                Button(L.t("open_folder")) { store.revealNotesFolder() }
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 12.5))
                    .foregroundColor(palette.textSecondary)
                    .frame(width: 28, height: 28)
                    .background(palette.pillBg)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .menuStyle(.borderlessButton)
            .fixedSize()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
        .background(palette.headerBg)
    }

    private func segmentedScopeBtn(_ title: String, icon: String, count: Int, target: NoteScope) -> some View {
        let active = store.filter == target
        return Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                store.filter = target
                if let first = store.filteredNotes.first {
                    store.selectedNoteId = first.id
                }
            }
        } label: {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 10.5))
                Text(title)
                    .font(.system(size: 12, weight: active ? .semibold : .medium))
                if count > 0 {
                    Text("\(count)")
                        .font(.system(size: 10, weight: .medium))
                        .opacity(active ? 0.85 : 0.6)
                        .monospacedDigit()
                }
            }
            .foregroundColor(active ? palette.accent : palette.textSecondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 4.5)
            .background(active ? palette.cardBg : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 6.5, style: .continuous))
            .shadow(color: active ? palette.cardShadow : .clear, radius: 2, x: 0, y: 1)
        }
        .buttonStyle(.plain)
    }

    // MARK: Left Pane - Collapsible Tag Drawer + Clean Card Feed
    private var cardFeedPane: some View {
        VStack(spacing: 0) {
            if case .trash = store.filter {
                if !store.filteredNotes.isEmpty {
                    HStack {
                        Spacer()
                        Button(L.t("empty_trash")) {
                            store.emptyTrash()
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 10)
                }
            } else if !store.allTags.isEmpty {
                tagDrawerSection
            }

            if store.filteredNotes.isEmpty {
                VStack(spacing: 10) {
                    Spacer()
                    Text(L.t("no_notes"))
                        .font(.system(size: 13))
                        .foregroundColor(palette.textSecondary)
                    if store.filter != .trash {
                        Button(L.t("create_first")) { store.createNewNote() }
                            .buttonStyle(.borderedProminent)
                            .tint(palette.accent)
                            .controlSize(.small)
                    }
                    Spacer()
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(store.filteredNotes) { note in
                            noteCard(note)
                        }
                    }
                    .padding(.leading, 14)
                    .padding(.trailing, 4)
                    .padding(.vertical, 12)
                }
            }
        }
    }

    private var tagDrawerSection: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.18)) {
                    store.showTagDrawer.toggle()
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: store.showTagDrawer ? "chevron.down" : "chevron.right")
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundColor(palette.textSecondary)
                        .frame(width: 12)
                    Image(systemName: "tag")
                        .font(.system(size: 10.5))
                        .foregroundColor(palette.accent)
                    Text(L.t("tags"))
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(palette.textPrimary)
                    Text("\(store.allTags.count)")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(palette.textSecondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1)
                        .background(palette.pillBg)
                        .clipShape(Capsule())
                        .monospacedDigit()
                    Spacer()
                    if case .tag(let current) = store.filter {
                        Text("#\(current)")
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundColor(palette.accent)
                            .lineLimit(1)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if store.showTagDrawer {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)], spacing: 6) {
                        ForEach(store.allTags, id: \.tag) { item in
                            let isSelected: Bool = {
                                if case .tag(let t) = store.filter { return t == item.tag }
                                return false
                            }()
                            Button {
                                withAnimation(.easeInOut(duration: 0.15)) {
                                    store.filter = isSelected ? .all : .tag(item.tag)
                                }
                            } label: {
                                HStack(spacing: 4) {
                                    Text("#\(item.tag)")
                                        .font(.system(size: 11, weight: isSelected ? .semibold : .medium))
                                        .lineLimit(1)
                                    Spacer(minLength: 2)
                                    Text("\(item.count)")
                                        .font(.system(size: 9.5))
                                        .opacity(0.7)
                                        .monospacedDigit()
                                }
                                .foregroundColor(isSelected ? palette.accent : palette.textSecondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(isSelected ? palette.pillActiveBg : palette.cardBg.opacity(0.75))
                                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                                        .stroke(isSelected ? palette.cardSelectedBorder : palette.border.opacity(0.6), lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.bottom, 10)
                }
                .frame(maxHeight: 168)
            }
        }
        .background(palette.headerBg.opacity(0.55))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(palette.border, lineWidth: 1)
        )
        .padding(.leading, 14)
        .padding(.trailing, 4)
        .padding(.top, 12)
    }

    private func noteCard(_ note: MemoNote) -> some View {
        let selected = store.selectedNoteId == note.id
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                if note.isPinned {
                    Circle().fill(palette.accent).frame(width: 6, height: 6)
                }
                Text(note.title.isEmpty ? L.t("untitled") : note.title)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(palette.textPrimary)
                    .lineLimit(1)
                Spacer()
                if !note.imagePaths.isEmpty {
                    Image(systemName: "photo")
                        .font(.system(size: 10))
                        .foregroundColor(palette.accent)
                }
            }

            Text(note.snippet.isEmpty ? L.t("empty_preview") : note.snippet)
                .font(.system(size: 11.5))
                .foregroundColor(palette.textSecondary)
                .lineLimit(2)

            HStack(spacing: 6) {
                Text(relativeTime(note.updatedAt))
                    .font(.system(size: 10))
                    .foregroundColor(palette.textSecondary.opacity(0.8))
                Spacer()
                if let firstTag = note.tags.first {
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            store.filter = .tag(firstTag)
                        }
                    } label: {
                        Text("#\(firstTag)")
                            .font(.system(size: 9.5, weight: .medium))
                            .foregroundColor(palette.accent)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 1.5)
                            .background(palette.pillActiveBg)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                if note.tags.count > 1 {
                    Text("+\(note.tags.count - 1)")
                        .font(.system(size: 9.5, weight: .medium))
                        .foregroundColor(palette.textSecondary.opacity(0.75))
                        .monospacedDigit()
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(selected ? palette.cardBg : palette.cardBg.opacity(0.68))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(selected ? palette.cardSelectedBorder : palette.border.opacity(0.6), lineWidth: selected ? 1.5 : 0.8)
        )
        .shadow(color: selected ? palette.cardShadow : .clear, radius: 6, x: 0, y: 2)
        .contentShape(Rectangle())
        .onTapGesture {
            store.selectedNoteId = note.id
        }
        .contextMenu {
            if note.isTrashed {
                Button(L.t("restore_note")) { store.restoreFromTrash(note.id) }
                Button(L.t("delete_forever"), role: .destructive) { store.deletePermanently(note.id) }
            } else {
                Button(note.isPinned ? L.t("unpin") : L.t("pin")) { store.togglePin(note.id) }
                Button(L.t("export_file")) {
                    store.selectedNoteId = note.id
                    store.exportActiveNote()
                }
                Divider()
                Button(L.t("move_trash"), role: .destructive) { store.moveToTrash(note.id) }
            }
        }
    }

    // MARK: Right Pane - Floating Paper Writing Sheet
    private var floatingSheetPane: some View {
        VStack(spacing: 0) {
            // Sheet toolbar
            HStack(spacing: 10) {
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        store.focusMode.toggle()
                    }
                } label: {
                    Image(systemName: store.focusMode ? "rectangle.split.2x1" : "arrow.up.left.and.arrow.down.right")
                        .font(.system(size: 12))
                        .foregroundColor(store.focusMode ? palette.accent : palette.textSecondary)
                }
                .buttonStyle(.plain)
                .help(L.t("focus_mode") + " (⌘\\)")

                if let idx = store.activeNoteIndex {
                    let content = store.notes[idx].content
                    let lineCount = max(1, content.components(separatedBy: .newlines).count)
                    Text(String(format: L.t("words_chars"), content.count, lineCount))
                        .font(.system(size: 11))
                        .foregroundColor(palette.textSecondary)
                        .monospacedDigit()

                    Text("·")
                        .foregroundColor(palette.textSecondary.opacity(0.45))

                    if let err = store.saveError {
                        HStack(spacing: 4) {
                            Circle().fill(Color.orange).frame(width: 6, height: 6)
                            Text(err)
                                .font(.system(size: 11))
                                .foregroundColor(.orange)
                                .lineLimit(1)
                        }
                    } else {
                        HStack(spacing: 4) {
                            Circle().fill(Color.green.opacity(0.8)).frame(width: 5.5, height: 5.5)
                            Text(L.t("saved"))
                                .font(.system(size: 11))
                                .foregroundColor(palette.textSecondary.opacity(0.8))
                        }
                    }
                }

                Spacer()

                if let idx = store.activeNoteIndex {
                    let note = store.notes[idx]
                    Button {
                        store.pickAndInsertImage()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "photo.badge.plus")
                                .font(.system(size: 11.5))
                        }
                        .foregroundColor(palette.textSecondary)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3.5)
                        .background(palette.pillBg)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .help(L.t("insert_image") + " (⇧⌘I)")

                    Button {
                        store.togglePin(note.id)
                    } label: {
                        Image(systemName: note.isPinned ? "pin.fill" : "pin")
                            .font(.system(size: 11.5))
                            .foregroundColor(note.isPinned ? palette.accent : palette.textSecondary)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3.5)
                            .background(note.isPinned ? palette.pillActiveBg : palette.pillBg)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .help(note.isPinned ? L.t("unpin") : L.t("pin"))

                    Button {
                        store.previewMode.toggle()
                    } label: {
                        Text(store.previewMode ? L.t("edit_md") : L.t("preview_md"))
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundColor(store.previewMode ? palette.accent : palette.textSecondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 3.5)
                            .background(store.previewMode ? palette.pillActiveBg : palette.pillBg)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    Button {
                        store.exportActiveNote()
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 11.5))
                            .foregroundColor(palette.textSecondary)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3.5)
                            .background(palette.pillBg)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .help(L.t("export_file") + " (⌘E)")
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 10)

            Rectangle().fill(palette.border).frame(height: 1)

            if let idx = store.activeNoteIndex {
                let noteId = store.notes[idx].id
                let binding = Binding<String>(
                    get: { store.notes.first(where: { $0.id == noteId })?.content ?? "" },
                    set: { store.updateContent(for: noteId, newContent: $0) }
                )

                if store.previewMode {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(Array(binding.wrappedValue.components(separatedBy: .newlines).enumerated()), id: \.offset) { _, line in
                                markdownLineView(line)
                            }
                        }
                        .frame(maxWidth: 700, alignment: .leading)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 30)
                        .frame(maxWidth: .infinity)
                    }
                } else {
                    MemoSheetEditor(
                        noteId: noteId,
                        text: binding,
                        fontSize: store.fontSize,
                        palette: palette,
                        onSavePastedImageAsync: { img, done in store.saveImageAttachmentAsync(img, completion: done) },
                        onSavePastedImageDataAsync: { data, done in store.saveImageDataAsync(data, completion: done) },
                        onSaveDroppedFile: { url in store.saveImageAttachment(from: url) },
                        onFallbackAppendToNote: { targetId, rel in store.appendImageMarkdown(relPath: rel, to: targetId) }
                    )

                    let imgs = store.notes[idx].imagePaths
                    if !imgs.isEmpty {
                        Rectangle().fill(palette.border).frame(height: 1)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(String(format: L.t("attachments_label"), imgs.count))
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(palette.textSecondary)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(imgs, id: \.self) { rel in
                                        if let nsImg = store.cachedThumbnail(for: rel, maxPixel: 200),
                                           let fileURL = store.resolveSafeImageURL(rel) {
                                            Image(nsImage: nsImg)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 86, height: 64)
                                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                                        .stroke(palette.border, lineWidth: 1)
                                                )
                                                .onTapGesture { NSWorkspace.shared.open(fileURL) }
                                                .help(fileURL.lastPathComponent)
                                        } else {
                                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                                .fill(palette.border.opacity(0.4))
                                                .frame(width: 86, height: 64)
                                                .overlay(
                                                    Image(systemName: "photo.badge.exclamationmark")
                                                        .foregroundColor(palette.textSecondary)
                                                )
                                                .help(rel)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(palette.headerBg.opacity(0.65))
                    }
                }
            } else {
                VStack(spacing: 12) {
                    Spacer()
                    Text(L.t("no_notes"))
                        .font(.system(size: 14))
                        .foregroundColor(palette.textSecondary)
                    Button(L.t("create_first")) { store.createNewNote() }
                        .buttonStyle(.borderedProminent)
                        .tint(palette.accent)
                    Spacer()
                }
            }
        }
        .background(palette.sheetBg)
        .clipShape(RoundedRectangle(cornerRadius: store.focusMode ? 0 : 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: store.focusMode ? 0 : 14, style: .continuous)
                .stroke(store.focusMode ? Color.clear : palette.border, lineWidth: 1)
        )
        .shadow(color: store.focusMode ? .clear : palette.cardShadow, radius: 10, x: 0, y: 3)
    }

    @ViewBuilder
    private func markdownLineView(_ line: String) -> some View {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        if let imgRel = extractInlineImagePath(trimmed) {
            if let nsImg = store.cachedThumbnail(for: imgRel, maxPixel: 1280),
               let safeURL = store.resolveSafeImageURL(imgRel) {
                Image(nsImage: nsImg)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 640, maxHeight: 420)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(palette.border, lineWidth: 1)
                    )
                    .padding(.vertical, 6)
                    .onTapGesture { NSWorkspace.shared.open(safeURL) }
            } else {
                Label("Missing image: \(imgRel)", systemImage: "photo.badge.exclamationmark")
                    .font(.system(size: 12))
                    .foregroundColor(palette.textSecondary)
                    .padding(10)
                    .background(palette.headerBg)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
        } else if trimmed.hasPrefix("### ") {
            Text(trimmed.dropFirst(4))
                .font(.system(size: store.fontSize + 2, weight: .semibold))
                .foregroundColor(palette.textPrimary)
                .padding(.top, 6)
        } else if trimmed.hasPrefix("## ") {
            Text(trimmed.dropFirst(3))
                .font(.system(size: store.fontSize + 5, weight: .bold))
                .foregroundColor(palette.textPrimary)
                .padding(.top, 10)
        } else if trimmed.hasPrefix("# ") {
            Text(trimmed.dropFirst(2))
                .font(.system(size: store.fontSize + 9, weight: .bold))
                .foregroundColor(palette.textPrimary)
                .padding(.top, 4)
        } else if trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") {
            HStack(alignment: .top, spacing: 8) {
                Text("•").foregroundColor(palette.accent).font(.system(size: store.fontSize, weight: .bold))
                Text(localizedMarkdown(String(trimmed.dropFirst(2))))
                    .font(.system(size: store.fontSize))
                    .foregroundColor(palette.textPrimary)
                    .lineSpacing(5)
            }
        } else if trimmed.isEmpty {
            Spacer().frame(height: 6)
        } else {
            Text(localizedMarkdown(line))
                .font(.system(size: store.fontSize))
                .foregroundColor(palette.textPrimary)
                .lineSpacing(6)
        }
    }

    private static let inlineImageRegex = try! NSRegularExpression(pattern: #"^!\[[^\]]*\]\(([^)\n]+)\)$"#, options: [])

    private func extractInlineImagePath(_ trimmedLine: String) -> String? {
        let ns = trimmedLine as NSString
        guard let m = Self.inlineImageRegex.firstMatch(in: trimmedLine, range: NSRange(location: 0, length: ns.length)) else { return nil }
        var p = ns.substring(with: m.range(at: 1)).trimmingCharacters(in: .whitespaces)
        if p.hasPrefix("<") && p.hasSuffix(">") { p = String(p.dropFirst().dropLast()) }
        return p
    }

    private func localizedMarkdown(_ raw: String) -> AttributedString {
        (try? AttributedString(markdown: raw)) ?? AttributedString(raw)
    }

    private func relativeTime(_ date: Date) -> String {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .abbreviated
        return f.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - AppDelegate (Flush Pending Saves on Quit / Focus Loss)

final class MemoCraftAppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        if let icnsURL = Bundle.main.url(forResource: "MemoCraft", withExtension: "icns"),
           let img = NSImage(contentsOf: icnsURL) {
            NSApplication.shared.applicationIconImage = img
        }
    }

    func applicationWillResignActive(_ notification: Notification) {
        Task { @MainActor in MemoStore.shared.flushAll() }
    }

    func applicationWillTerminate(_ notification: Notification) {
        MainActor.assumeIsolated { MemoStore.shared.flushAll() }
    }
}

// MARK: - App & Shortcuts

struct MemoCraftApp: App {
    @NSApplicationDelegateAdaptor(MemoCraftAppDelegate.self) var appDelegate
    @ObservedObject private var store = MemoStore.shared

    var body: some Scene {
        Window("MemoCraft", id: "main") {
            MemoCraftRootView(store: store)
        }
        .windowStyle(.titleBar)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Note") { store.createNewNote() }
                    .keyboardShortcut("n", modifiers: .command)
                Button("Open File…") { store.openExternalFile() }
                    .keyboardShortcut("o", modifiers: .command)
                Button("Save Now") { store.flushAll() }
                    .keyboardShortcut("s", modifiers: .command)
                Button("Export…") { store.exportActiveNote() }
                    .keyboardShortcut("e", modifiers: .command)
                Divider()
                Button("Insert Image…") { store.pickAndInsertImage() }
                    .keyboardShortcut("i", modifiers: [.command, .shift])
            }
            CommandMenu("View") {
                Button("Toggle Zen Mode") { store.focusMode.toggle() }
                    .keyboardShortcut("\\", modifiers: .command)
                Button("Toggle Preview") { store.previewMode.toggle() }
                    .keyboardShortcut("p", modifiers: [.command, .shift])
                Divider()
                Button("Increase Font Size") { store.fontSize = min(26, store.fontSize + 1) }
                    .keyboardShortcut("=", modifiers: .command)
                Button("Decrease Font Size") { store.fontSize = max(12, store.fontSize - 1) }
                    .keyboardShortcut("-", modifiers: .command)
            }
        }
    }
}

@inline(__always)
func requireCheck(_ cond: @autoclosure () -> Bool, _ msg: String) {
    if !cond() {
        fputs("SELF-TEST FAIL: \(msg)\n", stderr)
        exit(1)
    }
}

@main
enum MemoCraftEntry {
    static func main() {
        let args = Array(CommandLine.arguments.dropFirst())
        if args.contains("--version") || args.contains("-v") {
            print("MemoCraft \(MEMOCRAFT_VERSION)")
            return
        }
        if args.contains("--self-test") {
            let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("memocraft-selftest-\(UUID().uuidString)")
            defer { try? FileManager.default.removeItem(at: tmp) }
            MainActor.assumeIsolated {
                let s = MemoStore(customDir: tmp)
                let testImg = NSImage(size: NSSize(width: 64, height: 64), flipped: false) { rect in
                    NSColor.systemBlue.setFill()
                    rect.fill()
                    return true
                }
                let relImg = s.saveImageAttachment(testImg)!
                let n = s.createNewNote(initialContent: "# Test Note\nHello #malamute #测试\n![image](\(relImg))\n")
                s.flushSave(for: n.id)
                requireCheck(n.title == "Test Note", "title mismatch")
                requireCheck(n.tags.contains("malamute") && n.tags.contains("测试"), "tags mismatch")
                requireCheck(n.imagePaths == [relImg], "imagePaths mismatch")
                requireCheck(FileManager.default.fileExists(atPath: s.resolveImageURL(relImg).path), "image file missing on disk")
                let diskText = try? String(contentsOf: tmp.appendingPathComponent(n.filename), encoding: .utf8)
                requireCheck(diskText == n.content, "diskText mismatch")

                // P0-1: Attachment path traversal & symlink must be blocked
                let victimURL = tmp.appendingPathComponent("note.md")
                try? "# Victim\nKeep me safe\n".write(to: victimURL, atomically: true, encoding: .utf8)
                requireCheck(s.resolveSafeAttachmentURL("attachments/../note.md") == nil, "traversal attachments/../note.md must be blocked")
                requireCheck(s.resolveSafeAttachmentURL("attachments/sub/file.png") == nil, "nested attachment path must be blocked")
                requireCheck(s.resolveSafeAttachmentURL(relImg) != nil, "valid attachment path should resolve")
                let symURL = s.attachmentsDir.appendingPathComponent("sym.png")
                try? FileManager.default.createSymbolicLink(at: symURL, withDestinationURL: victimURL)
                requireCheck(s.resolveSafeAttachmentURL("attachments/sym.png") == nil, "symlink attachment must be blocked")
                requireCheck(s.resolveSafeImageURL("attachments/sym.png") == nil, "symlink image must be blocked")
                requireCheck(FileManager.default.fileExists(atPath: victimURL.path), "victim note.md must remain intact")

                // P0-2a: Non-dirty note must NOT overwrite external edits on disk when switching notes or flushing
                let extContent = "# External Edit\nUpdated outside MemoCraft\n"
                let extNoteURL = tmp.appendingPathComponent(n.filename)
                try? extContent.write(to: extNoteURL, atomically: true, encoding: .utf8)
                requireCheck(!s.dirtyNoteIds.contains(n.id), "clean note should not be marked dirty")
                let n2 = s.createNewNote(initialContent: "# Second Note\nClean switch target\n")
                s.selectedNoteId = n.id
                s.selectedNoteId = n2.id
                s.flushAll()
                let afterSwitch = try? String(contentsOf: extNoteURL, encoding: .utf8)
                requireCheck(afterSwitch == extContent, "non-dirty note must not overwrite external disk edit")

                // P0-2b: Dirty note with newer external mtime creates conflict backup before writing
                let conflictDir = tmp.appendingPathComponent("conflict-case")
                try? FileManager.default.createDirectory(at: conflictDir, withIntermediateDirectories: true)
                let cFile = conflictDir.appendingPathComponent("\(UUID().uuidString).md")
                try? "# Original\nInitial\n".write(to: cFile, atomically: true, encoding: .utf8)
                let s2 = MemoStore(customDir: conflictDir)
                requireCheck(s2.notes.count == 1, "expected 1 loaded note in conflictDir")
                let loadedId = s2.notes[0].id
                let newerExt = "# External Newer\nEdited externally\n"
                try? newerExt.write(to: cFile, atomically: true, encoding: .utf8)
                try? FileManager.default.setAttributes([.modificationDate: Date().addingTimeInterval(5)], ofItemAtPath: cFile.path)
                s2.updateContent(for: loadedId, newContent: "# In-App Edit\nLocal change\n")
                s2.flushSave(for: loadedId)
                let mainAfter = try? String(contentsOf: cFile, encoding: .utf8)
                requireCheck(mainAfter == "# In-App Edit\nLocal change\n", "in-app edit should be written")
                let dirItems = (try? FileManager.default.contentsOfDirectory(atPath: conflictDir.path)) ?? []
                let backups = dirItems.filter { $0.contains(".conflict-") && $0.hasSuffix(".md") }
                requireCheck(backups.count == 1, "conflict backup should be created")
                if let bName = backups.first {
                    let bText = try? String(contentsOf: conflictDir.appendingPathComponent(bName), encoding: .utf8)
                    requireCheck(bText == newerExt, "conflict backup must preserve external content")
                }

                // P1-1: Failed save preserves dirty state & error even when another note saves successfully
                let lockedDir = tmp.appendingPathComponent("locked-case")
                let s3 = MemoStore(customDir: lockedDir)
                let failNote = s3.createNewNote(initialContent: "# Note A\n")
                let okNote = s3.createNewNote(initialContent: "# Note B\n")
                s3.flushAll()
                let failFile = lockedDir.appendingPathComponent(failNote.filename)
                try? FileManager.default.setAttributes([.posixPermissions: 0o444], ofItemAtPath: failFile.path)
                try? FileManager.default.setAttributes([.posixPermissions: 0o555], ofItemAtPath: lockedDir.path)
                defer {
                    try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: lockedDir.path)
                    try? FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: failFile.path)
                }
                s3.updateContent(for: failNote.id, newContent: "# Note A modified\n")
                s3.flushSave(for: failNote.id)
                requireCheck(s3.dirtyNoteIds.contains(failNote.id), "failed save must keep note dirty")
                requireCheck(s3.saveErrors[failNote.id] != nil, "failed save must keep per-note error")
                // Delete failure must keep note in memory
                s3.deletePermanently(failNote.id)
                requireCheck(s3.notes.contains(where: { $0.id == failNote.id }), "failed trashItem must keep note in list")
                // Restore write permission for lockedDir so Note B saves cleanly, verify Note A error remains
                try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: lockedDir.path)
                s3.updateContent(for: okNote.id, newContent: "# Note B modified\n")
                s3.flushSave(for: okNote.id)
                requireCheck(!s3.dirtyNoteIds.contains(okNote.id), "Note B save should succeed")
                requireCheck(s3.dirtyNoteIds.contains(failNote.id), "Note B success must not clear Note A dirty state")
                requireCheck(s3.saveErrors[failNote.id] != nil, "Note B success must not clear Note A error")
                requireCheck(s3.saveError != nil, "aggregate saveError must remain visible")

                // P1-2: Large image downscales to max 4096px without TIFF intermediate
                if let bigCtx = CGContext(
                    data: nil,
                    width: 4400,
                    height: 2200,
                    bitsPerComponent: 8,
                    bytesPerRow: 0,
                    space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
                ), let bigCG = bigCtx.makeImage(),
                   let pngData = MemoStore.resizeAndEncodePNG(cgImage: bigCG, maxPixel: 4096),
                   let outSrc = CGImageSourceCreateWithData(pngData as CFData, nil),
                   let props = CGImageSourceCopyPropertiesAtIndex(outSrc, 0, nil) as? [CFString: Any] {
                    let pw = (props[kCGImagePropertyPixelWidth] as? NSNumber)?.intValue ?? 0
                    let ph = (props[kCGImagePropertyPixelHeight] as? NSNumber)?.intValue ?? 0
                    requireCheck(pw == 4096 && ph == 2048, "large image must downscale proportionally to max 4096px (got \(pw)x\(ph))")
                } else {
                    requireCheck(false, "failed to test large image downscaling")
                }

                print("SELF-TEST PASS: v\(MEMOCRAFT_VERSION), title=\(n.title), tags=\(n.tags), images=\(n.imagePaths), saved_bytes=\(diskText?.count ?? 0)")
            }
            return
        }
        MemoCraftApp.main()
    }
}
