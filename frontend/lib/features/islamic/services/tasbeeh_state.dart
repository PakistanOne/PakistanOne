class TasbeehPreset {
  final String id, name, arabic;
  final int? target;
  const TasbeehPreset(this.id, this.name, this.arabic, this.target);
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'arabic': arabic,
    'target': target,
  };
  static TasbeehPreset fromJson(Map<String, dynamic> j) => TasbeehPreset(
    j['id'] as String,
    j['name'] as String,
    j['arabic'] as String? ?? '',
    (j['target'] as num?)?.toInt(),
  );
}

class TasbeehState {
  static const presets = [
    TasbeehPreset('subhan', 'SubhanAllah', 'سُبْحَانَ اللَّهِ', 33),
    TasbeehPreset('hamd', 'Alhamdulillah', 'الْحَمْدُ لِلَّهِ', 33),
    TasbeehPreset('akbar', 'Allahu Akbar', 'اللَّهُ أَكْبَرُ', 33),
    TasbeehPreset('istighfar', 'Astaghfirullah', 'أَسْتَغْفِرُ اللَّهَ', 100),
    TasbeehPreset('free', 'Free count', 'ذِكْرُ اللَّهِ', null),
  ];
  List<TasbeehPreset> custom = [];
  String selected = 'subhan';
  int count = 0;
  String sessionId = DateTime.now().microsecondsSinceEpoch.toString();
  List<Map<String, dynamic>> records = [];
  TasbeehPreset get preset => [
    ...presets,
    ...custom,
  ].firstWhere((p) => p.id == selected, orElse: () => presets.first);
  bool get complete => preset.target != null && count >= preset.target!;
  bool increment() {
    if (complete) return false;
    count++;
    _record();
    return true;
  }

  bool decrement() {
    if (count == 0) return false;
    count--;
    _record();
    return true;
  }

  void _record() {
    final record = {
      'id': sessionId,
      'name': preset.name,
      'count': count,
      'target': preset.target,
      'complete': complete,
      'date': DateTime.now().toIso8601String(),
    };
    records.removeWhere((r) => r['id'] == sessionId);
    if (count > 0) records.insert(0, record);
    if (records.length > 100) records.removeRange(100, records.length);
  }

  void reset() {
    count = 0;
    sessionId = DateTime.now().microsecondsSinceEpoch.toString();
  }

  void select(String id) {
    if (selected == id) return;
    reset();
    selected = id;
  }

  Map<String, dynamic> toJson() => {
    'selected': selected,
    'count': count,
    'sessionId': sessionId,
    'records': records,
    'custom': custom.map((p) => p.toJson()).toList(),
  };
  static TasbeehState fromJson(Map<String, dynamic> j) {
    final s = TasbeehState();
    s.custom = ((j['custom'] as List?) ?? [])
        .map((p) => TasbeehPreset.fromJson(Map<String, dynamic>.from(p as Map)))
        .where((p) => p.target != null && p.target! > 0 && p.target! <= 10000)
        .toList();
    s.selected = j['selected'] as String? ?? 'subhan';
    s.count = ((j['count'] as num?)?.toInt() ?? 0).clamp(
      0,
      s.preset.target ?? 2147483647,
    );
    s.sessionId = j['sessionId'] as String? ?? s.sessionId;
    s.records = ((j['records'] as List?) ?? [])
        .take(100)
        .map((r) => Map<String, dynamic>.from(r as Map))
        .toList();
    return s;
  }
}
