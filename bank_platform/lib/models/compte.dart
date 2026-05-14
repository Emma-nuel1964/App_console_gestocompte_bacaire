class Compte {
  int? id;
  String numeroCompte;
  double solde;
  int typeCompteId;
  int utilisateurId;
  int banqueId;
  String statut;          // Actif, Bloqué, Clôturé, En attente
  DateTime? dateOuverture;

  Compte({
    this.id,
    required this.numeroCompte,
    this.solde = 0.0,
    required this.typeCompteId,
    required this.utilisateurId,
    required this.banqueId,
    this.statut = 'En attente',
    this.dateOuverture,
  });

  factory Compte.fromMap(Map<String, dynamic> m) {
    return Compte(
      id:             m['id'],
      numeroCompte:   m['numero_compte'],
      solde:          double.parse(m['solde'].toString()),
      typeCompteId:   m['type_compte_id'],
      utilisateurId:  m['utilisateur_id'],
      banqueId:       m['banque_id'],
      statut:         m['statut'] ?? 'En attente',
      dateOuverture:  m['date_ouverture'] != null
                        ? DateTime.parse(m['date_ouverture'])
                        : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'numero_compte':  numeroCompte,
      'solde':          solde,
      'type_compte_id': typeCompteId,
      'utilisateur_id': utilisateurId,
      'banque_id':      banqueId,
      'statut':         statut,
    };
  }

  bool get estActif => statut == 'Actif';

  @override
  String toString() => 'Compte[$id] $numeroCompte — Solde: $solde FCFA — $statut';
}