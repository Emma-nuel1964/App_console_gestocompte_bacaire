class Banque {
  int? id;
  String raisonSociale;
  String email;
  String motDePasse;
  String nomResponsable;
  String prenomResponsable;
  String telephone;
  String categorie;       // Commerciale, Islamique, Coopérative, Microfinance
  int adresseId;
  int fraisCreationId;
  String statut;          // En attente, Active, Suspendue
  DateTime? dateCreation;

  Banque({
    this.id,
    required this.raisonSociale,
    required this.email,
    required this.motDePasse,
    required this.nomResponsable,
    required this.prenomResponsable,
    required this.telephone,
    required this.categorie,
    required this.adresseId,
    required this.fraisCreationId,
    this.statut = 'En attente',
    this.dateCreation,
  });

  factory Banque.fromMap(Map<String, dynamic> m) {
    return Banque(
      id:                 m['id'],
      raisonSociale:      m['raison_sociale'],
      email:              m['email'],
      motDePasse:         m['mot_de_passe'],
      nomResponsable:     m['nom_responsable'],
      prenomResponsable:  m['prenom_responsable'],
      telephone:          m['telephone'],
      categorie:          m['categorie'],
      adresseId:          m['adresse_id'],
      fraisCreationId:    m['frais_creation_id'],
      statut:             m['statut'] ?? 'En attente',
      dateCreation:       m['date_creation'] != null
                            ? DateTime.parse(m['date_creation'])
                            : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'raison_sociale':     raisonSociale,
      'email':              email,
      'mot_de_passe':       motDePasse,
      'nom_responsable':    nomResponsable,
      'prenom_responsable': prenomResponsable,
      'telephone':          telephone,
      'categorie':          categorie,
      'adresse_id':         adresseId,
      'frais_creation_id':  fraisCreationId,
      'statut':             statut,
    };
  }

  @override
  String toString() => 'Banque[$id] $raisonSociale — $statut';
}