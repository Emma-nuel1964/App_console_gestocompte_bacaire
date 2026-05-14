class Agent {
  int? id;
  String nom;
  String prenom;
  String email;
  String motDePasse;
  String telephone;
  int banqueId;
  String statut;
  DateTime? dateCreation;

  Agent({
    this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.motDePasse,
    required this.telephone,
    required this.banqueId,
    this.statut = 'Actif',
    this.dateCreation,
  });

  factory Agent.fromMap(Map<String, dynamic> m) {
    return Agent(
      id: m['id'],
      nom: m['nom'],
      prenom: m['prenom'],
      email: m['email'],
      motDePasse: m['mot_de_passe'],
      telephone: m['telephone'],
      banqueId: m['banque_id'],
      statut: m['statut'] ?? 'Actif',
      dateCreation: m['date_creation'] != null
          ? DateTime.parse(m['date_creation'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'mot_de_passe': motDePasse,
      'telephone': telephone,
      'banque_id': banqueId,
      'statut': statut,
    };
  }

  String get nomComplet => '$prenom $nom';

  @override
  String toString() => 'Agent[$id] $nomComplet — Banque: $banqueId';
}
