class Adresse {
  int? id;
  String rue;
  String ville;
  String pays;

  Adresse({
    this.id,
    required this.rue,
    required this.ville,
    this.pays = 'Congo',
  });

  factory Adresse.fromMap(Map<String, dynamic> m) {
    return Adresse(
      id:   m['id'],
      rue:  m['rue'],
      ville: m['ville'],
      pays:  m['pays'] ?? 'Congo',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'rue':   rue,
      'ville': ville,
      'pays':  pays,
    };
  }

  @override
  String toString() => '$rue, $ville, $pays';
}