/// Model yang merepresentasikan satu data orang (nama).
class PersonModel {
  final int id;
  final String name;

  const PersonModel({
    required this.id,
    required this.name,
  });

  /// Huruf pertama dari nama, digunakan untuk pengelompokan alfabet.
  String get initialLetter => name.isNotEmpty ? name[0].toUpperCase() : '';

  /// Factory constructor dari Map (hasil query SQLite).
  factory PersonModel.fromMap(Map<String, dynamic> map) {
    return PersonModel(
      id: map['id'] as int,
      name: map['name'] as String,
    );
  }

  /// Konversi ke Map (untuk INSERT ke SQLite).
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }

  @override
  String toString() => 'PersonModel(id: $id, name: $name)';
}
