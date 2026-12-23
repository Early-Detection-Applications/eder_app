class KepakaranModel {
  final int? id;
  final String? nama;
  final String? institusi;
  final String? email;
  final String? foto;
  final int? urutan;

  const KepakaranModel({
    this.id,
    this.nama,
    this.institusi,
    this.email,
    this.foto,
    this.urutan,
  });

  factory KepakaranModel.fromJson(Map<String, dynamic> json) {
    return KepakaranModel(
      id: _parseInt(json['id']),
      nama: json['nama'] as String?,
      institusi: json['institusi'] as String?,
      email: json['email'] as String?,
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
