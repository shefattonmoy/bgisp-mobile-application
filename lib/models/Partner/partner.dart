class Partner {
  final int id;
  final String name;
  final String? logo;
  final String? description;
  final String? type;
  final String? website;

  const Partner({
    required this.id,
    required this.name,
    this.logo,
    this.description,
    this.type,
    this.website,
  });

  factory Partner.fromJson(Map<String, dynamic> json) {
    String? s(dynamic v) {
      if (v == null) return null;
      final t = v.toString().trim();
      return t.isEmpty ? null : t;
    }

    return Partner(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      logo: s(json['logo']),
      description: s(json['description']),
      type: s(json['type']),
      website: s(json['website']),
    );
  }
}