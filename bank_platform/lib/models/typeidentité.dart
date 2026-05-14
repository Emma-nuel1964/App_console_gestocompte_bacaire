class TypeIdentite {
  int? id;
  String libelle;

  TypeIdentite({this.id, required this.libelle});

  factory TypeIdentite.fromMap(Map<String, dynamic> m) {
    return TypeIdentite(id: m['id'], libelle: m['libelle']);
  }

  Map<String, dynamic> toMap() => {'libelle': libelle};

  @override
  String toString() => libelle;
}