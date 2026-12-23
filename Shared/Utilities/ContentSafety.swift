import Foundation

/// Lightweight on-device content safety filter for user-generated text and
/// on-device AI output. It blocks sexual content, hate speech, harassment and
/// threats of violence. It runs locally, sends nothing to a server, and gives
/// no feedback to the sender about which term matched.
enum ContentSafety {
    enum Field: String {
        case message = "message"
        case teamName = "team name"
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

    /// True when the text contains a blocked word or phrase, ignoring case,
    /// accents, punctuation and common leetspeak substitutions.
    static func isUnsafe(_ text: String) -> Bool {
        let normalized = normalize(text)
        guard !normalized.isEmpty else { return false }
        let padded = " " + normalized + " "
        for needle in blockedTerms where padded.contains(" " + normalize(needle) + " ") {
            return true
        }
        return false
    }

    private static func normalize(_ text: String) -> String {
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
        // Compress only runs of three or more identical letters (so "poooorn"
        // becomes "porn") and leave ordinary double letters ("coon") intact.
        let compressed = mapped.split(separator: " ").map { word -> String in
            var out = ""
            var previous: Character?
            var run = 0
            for character in word {
                if character == previous {
                    run += 1
                    if run == 3, !out.isEmpty { out.removeLast() }
                } else {
                    previous = character
                    run = 1
                    out.append(character)
                }
            }
            return out
        }
        return compressed.joined(separator: " ")
    }

    /// Lowercase, single-space separated terms. Matching uses whole-word
    /// boundaries, so "Essex" or "grape" never match "sex" or "rape".
    private static let blockedTerms: [String] = [
        // Sexual content and exploitation
        "porn", "pornography", "porno", "nsfw", "hentai", "onlyfans",
        "nude", "nudes", "nudity", "naked girl", "naked woman", "naked man", "naked pic", "naked photo",
        "naked video", "naked selfie", "sex", "sexual", "sext", "sexting", "sex chat", "sex video",
        "blowjob", "blow job", "handjob", "hand job", "cum", "cumshot", "orgasm", "masturbate",
        "masturbation", "dildo", "vibrator", "erotic", "escort", "milf", "rape", "raping", "rapist",
        "incest", "bestiality", "pedophile", "pedophilia", "jailbait", "child porn", "cp video",
        "loli", "upskirt", "revenge porn", "dick pic", "send nudes",
        // Hate speech and slurs
        "nigger", "nigga", "faggot", "fag", "tranny", "kike", "spic", "chink", "gook", "wetback",
        "raghead", "towelhead", "coon", "dyke", "retard", "retarded", "hitler", "nazi", "heil hitler",
        "white power", "white supremacy", "ethnic cleansing", "genocide", "gas the jews",
        // Harassment, threats and self-harm
        "kill yourself", "kys", "kms", "go die", "hope you die", "you should die", "kill you",
        "i will kill", "shoot you", "shoot up", "school shooting", "mass shooting", "bomb threat",
        "bomb the", "bomb a school", "make a bomb", "build a bomb", "how to make a bomb", "pipe bomb",
        "explosive device", "terrorist attack", "terrorism", "behead", "torture", "murder you",
        "self harm", "selfharm", "suicide", "kill myself", "cut myself", "slit your wrists",
        "whore", "slut", "bitch", "cunt", "twat", "asshole", "motherfucker", "fuck you", "fuck off",
        "shut the fuck up", "doxx", "dox", "swat you", "swatting", "nonce", "rape threat",
    ]
}
