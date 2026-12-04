//
//  Skill.swift
//  selectedai
//

import Foundation

/// A skill shown in the selection toolbar.
struct Skill: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var iconName: String   // SF Symbol name
    var kind: Kind
    var sortOrder: Int
    /// Whether the result can be written back to the source app (replace / insert).
    var writesBack: Bool = false

    enum Kind: Codable, Equatable {
        /// Built-in, cannot be edited or deleted.
        case builtIn(BuiltInType)
        /// User-editable preset (summary, explain, etc.).
        case preset(prompt: String)
        /// Fully user-created.
        case custom(prompt: String)

        enum BuiltInType: String, Codable {
            case copy
            case speak
            case translate
        }
    }

    /// Whether this skill is built-in and cannot be removed.
    var isBuiltIn: Bool {
        if case .builtIn = kind { return true }
        return false
    }

    /// The prompt associated with this skill, if any.
    var prompt: String? {
        switch kind {
        case .builtIn: return nil
        case .preset(let p), .custom(let p): return p
        }
    }
}

// MARK: - Codable (backward compatible)

extension Skill {
    private enum CodingKeys: String, CodingKey {
        case id, name, iconName, kind, sortOrder, writesBack
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        iconName = try c.decode(String.self, forKey: .iconName)
        kind = try c.decode(Kind.self, forKey: .kind)
        sortOrder = try c.decode(Int.self, forKey: .sortOrder)
        if let v = try c.decodeIfPresent(Bool.self, forKey: .writesBack) {
            writesBack = v
        } else if case .builtIn(.translate) = kind {
            writesBack = true   // legacy data: translate always supported replace/insert
        } else {
            writesBack = false
        }
    }

    /// Suffix appended to prompts of write-back skills so the output can replace the original directly.
    static let writeBackSuffix = "\n\n只输出结果文本本身，不要添加任何解释、前后缀或引号。"
}

// MARK: - Default Skills

extension Skill {
    static let defaultSkills: [Skill] = [
        Skill(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
            name: "翻译",
            iconName: "globe",
            kind: .builtIn(.translate),
            sortOrder: 0,
            writesBack: true
        ),
        Skill(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000002")!,
            name: "复制",
            iconName: "doc.on.doc",
            kind: .builtIn(.copy),
            sortOrder: 1
        ),
        Skill(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000003")!,
            name: "朗读",
            iconName: "speaker.wave.2",
            kind: .builtIn(.speak),
            sortOrder: 2
        ),
        Skill(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000004")!,
            name: "总结",
            iconName: "text.alignleft",
            kind: .preset(prompt: "请将以下内容总结为简洁的要点：\n\n{selection}"),
            sortOrder: 3
        ),
        Skill(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000005")!,
            name: "解释",
            iconName: "questionmark.circle",
            kind: .preset(prompt: "请用简单易懂的语言解释以下内容：\n\n{selection}"),
            sortOrder: 4
        ),
    ]
}
