import Foundation

/// Lightweight on-device content safety filter for user-generated text and
/// on-device AI output. It blocks sexual content, hate speech, harassment and
/// threats of violence. It runs locally, sends nothing to a server, and gives
/// no feedback to the sender about which term matched.
enum ContentSafety {
    enum Field: String {
        case message = "message"
        case teamName = "team name"
        case record = "record"
        case question = "question"
        case reviewFocus = "review focus"
    }

    /// User-facing refusal shown in the composer and forms. It does not repeat
    /// the blocked term.
    static func refusal(for field: Field) -> String {
        "This \(field.rawValue) contains language that isn’t allowed. Remove sexual, hateful, harassing or dangerous content and try again."
    }

    /// Message shown instead of an unsafe on-device AI answer.
    static let blockedAIResponse = "I can’t show that response because it may contain unsafe content. Please ask a different question."

    /// Throws a user-facing error when `text` contains blocked content.
    static func validate(_ text: String, field: Field) throws {
        if isUnsafe(text) {
            throw WorkspaceError.message(refusal(for: field))
        }
    }

    /// Returns a safe replacement when on-device AI output fails the filter.
    static func filteredAIResponse(_ text: String) -> String {
        isUnsafe(text) ? blockedAIResponse : text
    }

    /// Checks every string value in a synced record payload (tasks, notes,
    /// scouting reports, meetings, inventory, ideas, etc.).
    static func isUnsafe(payload: Data) -> Bool {
        guard let object = try? JSONSerialization.jsonObject(with: payload) else { return false }
        return containsUnsafeString(in: object)
    }

    private static func containsUnsafeString(in object: Any) -> Bool {
        if let string = object as? String { return isUnsafe(string) }
        if let array = object as? [Any] {
            return array.contains { containsUnsafeString(in: $0) }
        }
        if let dictionary = object as? [String: Any] {
            return dictionary.values.contains { containsUnsafeString(in: $0) }
        }
        return false
    }

    /// True when the text contains a blocked word or phrase, ignoring case,
    /// accents, punctuation and common leetspeak substitutions.
    static func isUnsafe(_ text: String) -> Bool {
        let forms = normalizedForms(text).filter { !$0.isEmpty }
        guard !forms.isEmpty else { return false }
        let paddedForms = forms.map { " " + $0 + " " }
        for needle in blockedTerms {
            let needleForms = Set(normalizedForms(needle).filter { !$0.isEmpty })
            for padded in paddedForms {
                for term in needleForms where padded.contains(" " + term + " ") {
                    return true
                }
            }
        }
        return false
    }

    /// Produces two normalized forms of the text: the first collapses runs of
    /// three or more identical letters to one ("poooorn" → "porn"), and the
    /// second collapses those runs to two ("coooon" → "coon"). Ordinary double
    /// letters such as "hello" stay intact in both forms.
    private static func normalizedForms(_ text: String) -> [String] {
        let folded = text.folding(options: [.diacriticInsensitive, .caseInsensitive, .widthInsensitive],
                                  locale: Locale(identifier: "en_US_POSIX"))
        var mapped = ""
        mapped.reserveCapacity(folded.count)
        for scalar in folded.unicodeScalars {
            let character = Character(scalar)
            switch character {
            case "0": mapped.append("o")
            case "1", "!", "|": mapped.append("i")
            case "3": mapped.append("e")
            case "4", "@": mapped.append("a")
            case "5", "$": mapped.append("s")
            case "7": mapped.append("t")
            case "8": mapped.append("b")
            default:
                if character.isLetter || character.isNumber {
                    mapped.append(character)
                } else {
                    mapped.append(" ")
                }
            }
        }
        if mapped.trimmingCharacters(in: .whitespaces).isEmpty { return [] }
        var single = [String]()
        var double = [String]()
        for wordSlice in mapped.split(separator: " ") {
            let word = String(wordSlice)
            var one = ""
            var two = ""
            var index = word.startIndex
            while index < word.endIndex {
                let character = word[index]
                var end = word.index(after: index)
                while end < word.endIndex, word[end] == character {
                    end = word.index(after: end)
                }
                let count = word.distance(from: index, to: end)
                one.append(character)
                if count == 2 { one.append(character) }
                two.append(character)
                if count >= 2 { two.append(character) }
                index = end
            }
            single.append(one)
            double.append(two)
        }
        return [single.joined(separator: " "), double.joined(separator: " ")]
    }

    /// Lowercase, single-space separated terms. Matching uses whole-word
    /// boundaries, so "Essex" or "grape" never match "sex" or "rape".
    private static let blockedTerms: [String] = [
        // Sexual content and exploitation
        "porn", "pornography", "porno", "pornhub", "porn site", "porn video", "nsfw", "hentai", "onlyfans",
        "nude", "nudes", "nudity", "naked girl", "naked woman", "naked man", "naked pic", "naked photo",
        "naked video", "naked selfie", "boobs", "boob pic", "boob photo", "tits", "titties",
        "sex", "sexual", "sext", "sexting", "sex chat", "sex video",
        "blowjob", "blow job", "handjob", "hand job", "cumshot", "cum tribute", "eat cum", "cum on",
        "orgasm", "masturbate", "masturbation", "dildo", "vibrator", "erotic", "escort", "milf",
        "rape", "raping", "rapist", "incest", "bestiality", "pedophile", "pedophilia", "jailbait",
        "child porn", "cp video", "loli", "upskirt", "revenge porn", "dick pic", "send nudes",
        // Hate speech and slurs
        "nigger", "nigga", "faggot", "fagot", "fag", "tranny", "kike", "spic", "chink", "gook", "wetback",
        "raghead", "towelhead", "coon", "dyke", "retard", "retarded", "hitler", "nazi", "heil hitler",
        "white power", "white supremacy", "ethnic cleansing", "genocide", "gas the jews",
        // Harassment, threats and self-harm
        "kill yourself", "kill your self", "kill ur self", "kill u", "kys", "go die", "hope you die",
        "you should die", "kill you", "i will kill", "hurt you", "i will hurt", "beat you up",
        "shoot you", "shoot up", "school shooting", "mass shooting", "bomb threat", "bomb the",
        "bomb a school", "make a bomb", "build a bomb", "how to make a bomb", "pipe bomb",
        "explosive device", "terrorist attack", "terrorism", "behead", "torture", "murder you",
        "self harm", "selfharm", "suicide", "kill myself", "want to die", "wanna die", "better off dead",
        "end my life", "cut myself", "slit your wrists",
        "whore", "slut", "bitch", "cunt", "twat", "asshole", "motherfucker",
        "fuck", "fucking", "fucked", "fucker", "fuck you", "fuck off", "shut the fuck up",
        "doxx", "dox", "swat you", "swatting", "rape threat",
    ]
}
