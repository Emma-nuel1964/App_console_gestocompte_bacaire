class Administrateur {
  int? id;
  String nom;
  String prenom;
  String login;
  String motDePasse;
  String telephone;
  DateTime? dateCreation;

  Administrateur({
    this.id,
    required this.nom,
    required this.prenom,
    required this.login,
    required this.motDePasse,
    required this.telephone,
    this.dateCreation,
  });

  factory Administrateur.fromMap(Map<String, dynamic> m) {
    return Administrateur(
      id: m['id'],
      nom: m['nom'],
      prenom: m['prenom'],
      login: m['login'],
      motDePasse: m['mot_de_passe'],
      telephone: m['telephone'],
      dateCreation: m['date_creation'] != null
          ? DateTime.parse(m['date_creation'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'prenom': prenom,
      'login': login,
      'mot_de_passe': motDePasse,
      'telephone': telephone,
    };
  }

  String get nomComplet => '$prenom $nom';

  @override
  String toString() => 'Admin[$id] $nomComplet';
}
