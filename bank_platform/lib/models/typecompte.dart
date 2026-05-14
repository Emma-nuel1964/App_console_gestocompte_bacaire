class TypeCompte {
  int? id;
  String libelle;
  double tauxInteret;

  TypeCompte({
    this.id,
    required this.libelle,
    this.tauxInteret = 0.00,
  });

  factory TypeCompte.fromMap(Map<String, dynamic> m) {
    return TypeCompte(
      id:           m['id'],
      libelle:      m['libelle'],
      tauxInteret:  double.parse(m['taux_interet'].toString()),
    );
  }

  Map<String, dynamic> toMap() => {
    'libelle':      libelle,
    'taux_interet': tauxInteret,
  };

  @override
  String toString() => '$libelle (taux: $tauxInteret%)';
}