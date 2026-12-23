class TopCoreSkillModel {
  final int? id;
  final String? namaVariabel;
  final String? penjelasan;
  final String? tambahan;
  final String? link;
  final String? foto;
  final int? urutan;

  const TopCoreSkillModel({
    this.id,
    this.namaVariabel,
    this.penjelasan,
    this.tambahan,
    this.link,
    this.foto,
    this.urutan,
  });

  factory TopCoreSkillModel.fromJson(Map<String, dynamic> json) {
    return TopCoreSkillModel(
      id: _parseInt(json['id']),
      namaVariabel: json['nama_variabel'] as String?,
      penjelasan: json['penjelasan'] as String?,
      tambahan: json['tambahan'] as String?,
      link: json['link'] as String?,
      foto: json['foto'] as String?,
      urutan: _parseInt(json['urutan']),
    );
  }

  static int? _parseInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }
}
