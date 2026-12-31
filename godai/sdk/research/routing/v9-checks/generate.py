"""Generate the standalone V9 dialogue layer on the frozen V8 implementation."""
from pathlib import Path
root = Path(__file__).resolve().parent
rules = (root/'patterns.txt').read_text().splitlines()
pattern = '^(und |and |also |so |bitte |please )?('+'|'.join(rules)+')( bitte| genau| please)?$'
messages = [line.split('|') for line in (root/'prompts.txt').read_text().splitlines()]
def source(ext):
    return (root.parent/f'GodaiEmbeddingV8.{ext}').read_text().replace('V8','V9')
def write(ext,src):
    assert 'depth >= 2' in src and 'depth >= 4' in src
    (root.parent/f'GodaiEmbeddingV9.{ext}').write_text(src)

swift = source('swift')
prompts = '\n'.join(f'            case .{key}: return language == .de ? "{de}" : "{en}"' for key,de,en in messages)
swift = swift.replace('    public enum Result:', '''    public enum Reason: String, Sendable {
        case missing, ambiguous, mismatch, limit
        public func prompt(_ language: GodaiClarifier.Language) -> String {
            switch self {
'''+prompts+'''
            }
        }
    }
    public enum Result:''').replace(', needsContext\n',', needsContext(Reason)\n')
swift = swift.replace('private enum Link { case none, previous, cue(String) }',
    'private static let specific = try! NSRegularExpression(pattern: "'+pattern+'")\n    private enum Link { case none, previous, specific, cue(String) }')
swift = swift.replace('        for prefix in ["und ", "and ", "also "', '''        if specific.firstMatch(in: q, range: NSRange(q.startIndex..., in: q)) != nil { return .specific }
        for prefix in ["und ", "and ", "also "''')
swift = swift.replace('return .needsContext\n','return .needsContext(.ambiguous)\n',1)
swift = swift.replace('func missing() -> Result', 'func missing(_ reason: Reason) -> Result').replace('return .needsContext\n','return .needsContext(reason)\n')
swift = swift.replace('guard let previous, previous.depth < 2 else { return missing() }','''guard let previous else { return missing(.missing) }
                if previous.depth >= 4 { return missing(.limit) }
                if previous.depth >= 2 {
                    guard let profile = profiles[key], Self.similarity(previous.vector,profile) >= 0.80
                        else { return missing(.limit) }
                    if case .previous = link { return missing(.limit) }
                }''').replace('return missing()', 'return missing(.mismatch)')
swift = swift.replace('                    vector = mixed.map { $0 / norm }','''                    let candidate = mixed.map { $0 / norm }
                    if let profile = profiles[key], Self.similarity(candidate,profile) < 0.80 {
                        return missing(.mismatch)
                    }
                    vector = candidate''')
swift = swift.replace('        if case .cue = link(text) { return Evidence() }','''        switch link(text) {
        case .none: break
        default: return Evidence()
        }''')
swift = swift.replace('        if evidence.conflict {','''        if case .specific = link {
            step = topics.begin(text, language: language)
        } else if evidence.conflict {''')
write('swift',swift)

kt = source('kt')
prompts = ',\n'.join(f'        {key.upper()}("{de}", "{en}")' for key,de,en in messages)
kt = kt.replace('    sealed class Result {','''    enum class Reason(private val de: String, private val en: String) {
'''+prompts+''';
        fun prompt(language: GodaiClarifier.Language) = if (language == GodaiClarifier.Language.DE) de else en
    }
    sealed class Result {''').replace('object NeedsContext : Result()', 'class NeedsContext(val reason: Reason) : Result()')
kt = kt.replace('object Previous : Link()', 'object Previous : Link()\n        object Specific : Link()')
kt = kt.replace('        private val prefixes', '        private val specific = Regex("'+pattern+'")\n        private val prefixes')
kt = kt.replace('            for (prefix in listOf("und "', '''            if (specific.matches(q)) return Link.Specific
            for (prefix in listOf("und "''')
kt = kt.replace('return Result.NeedsContext\n','return Result.NeedsContext(Reason.AMBIGUOUS)\n',1)
kt = kt.replace('fun missing(): Result','fun missing(reason: Reason): Result').replace('return Result.NeedsContext\n','return Result.NeedsContext(reason)\n')
kt = kt.replace('if (previous == null || previous.depth >= 2) return missing()', '''if (previous == null) return missing(Reason.MISSING)
                if (previous.depth >= 4) return missing(Reason.LIMIT)
                if (previous.depth >= 2 && (profile == null || similarity(previous.vector,profile) < .80 ||
                    link is Link.Previous)) return missing(Reason.LIMIT)''').replace('return missing()', 'return missing(Reason.MISMATCH)')
kt = kt.replace('                    vector = mixed.map { it / norm }','''                    val candidate = mixed.map { it / norm }
                    if (profile != null && similarity(candidate,profile) < .80) return missing(Reason.MISMATCH)
                    vector = candidate''')
kt = kt.replace('if (link(text) is Link.Cue)', 'if (link(text) !is Link.None)')
kt = kt.replace('val step = if (evidence.conflict) {','''val step = if (link(text) is Link.Specific) {
            topics.begin(text, language)
        } else if (evidence.conflict) {''')
write('kt',kt)
