class ModePaiement {
  int? id;
  String libelle;

  ModePaiement({this.id, required this.libelle});

  factory ModePaiement.fromMap(Map<String, dynamic> m) {
    return ModePaiement(id: m['id'], libelle: m['libelle']);
  }

  Map<String, dynamic> toMap() => {'libelle': libelle};

  @override
  String toString() => libelle;
}