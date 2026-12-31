/// Bundled word-pack model (assets/content/words_pack.json).
/// 12 words/day × 365 days = 4,380 entries; every entry carries
/// 1 synonym + 1 antonym. Updated in quarterly/half-yearly bunches:
/// a newer bundled pack triggers the in-app "What's New" update flow.
class WordPackEntry {
  const WordPackEntry({
    required this.word,
    required this.tamil,
    required this.synonym,
    required this.antonym,
    required this.kind,
    required this.pos,
    required this.brief,
    required this.example,
  });

  final String word;
  final String tamil;
  final String synonym;
  final String antonym;
  final String kind; // word | syn | ant | phrase
  final String pos; // v | a | n
  final String brief;
  final String example;

  /// Entry array layout in JSON: [word, ta, syn, ant, kind, pos, brief, ex]
  factory WordPackEntry.fromArray(List<dynamic> a) => WordPackEntry(
        word: a[0].toString(),
        tamil: a[1].toString(),
        synonym: a[2].toString(),
        antonym: a[3].toString(),
        kind: a[4].toString(),
        pos: a[5].toString(),
        brief: a[6].toString(),
        example: a[7].toString(),
      );
}

class WordPackUpdate {
  const WordPackUpdate({
    required this.version,
    required this.date,
    required this.addedEntries,
    required this.notes,
  });

  final String version;
  final String date;
  final int addedEntries;
  final List<String> notes;

  factory WordPackUpdate.fromJson(Map<String, dynamic> json) =>
      WordPackUpdate(
        version: json['version'] as String? ?? '',
        date: json['date'] as String? ?? '',
        addedEntries: json['addedEntries'] as int? ?? 0,
        notes: (json['notes'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
      );
}

class WordPack {
  const WordPack({
    required this.version,
    required this.generatedForDays,
    required this.entriesPerDay,
    required this.entries,
    required this.updates,
  });

  final String version;
  final int generatedForDays;
  final int entriesPerDay;
  final List<WordPackEntry> entries;
  final List<WordPackUpdate> updates;

  factory WordPack.fromJson(Map<String, dynamic> json) => WordPack(
        version: json['packVersion'] as String? ?? '0.0.0',
        generatedForDays: json['generatedForDays'] as int? ?? 365,
        entriesPerDay: json['entriesPerDay'] as int? ?? 12,
        entries: (json['entries'] as List<dynamic>? ?? const [])
            .map((e) => WordPackEntry.fromArray(e as List<dynamic>))
            .toList(),
        updates: (json['updates'] as List<dynamic>? ?? const [])
            .map((e) => WordPackUpdate.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  /// Updates newer than [installedVersion], oldest first.
  List<WordPackUpdate> updatesAfter(String installedVersion) => updates
      .where((u) => compareVersions(u.version, installedVersion) > 0)
      .toList()
    ..sort((a, b) => compareVersions(a.version, b.version));

  static int compareVersions(String a, String b) {
    List<int> parse(String v) => v
        .split('.')
        .map((p) => int.tryParse(p.trim()) ?? 0)
        .toList();
    final pa = parse(a), pb = parse(b);
    final n = pa.length > pb.length ? pa.length : pb.length;
    for (var i = 0; i < n; i++) {
      final x = i < pa.length ? pa[i] : 0;
      final y = i < pb.length ? pb[i] : 0;
      if (x != y) return x.compareTo(y);
    }
    return 0;
  }
}
