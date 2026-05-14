class Contrat {
  int? id;
  int utilisateurId;
  int banqueId;
  int compteId;
  DateTime? dateDebut;
  DateTime? dateFin;
  String statut;          // Actif, Résilié, Suspendu

  Contrat({
    this.id,
    required this.utilisateurId,
    required this.banqueId,
    required this.compteId,
    this.dateDebut,
    this.dateFin,
    this.statut = 'Actif',
  });

  factory Contrat.fromMap(Map<String, dynamic> m) {
    return Contrat(
      id:            m['id'],
      utilisateurId: m['utilisateur_id'],
      banqueId:      m['banque_id'],
      compteId:      m['compte_id'],
      dateDebut:     m['date_debut'] != null
                       ? DateTime.parse(m['date_debut'])
                       : null,
      dateFin:       m['date_fin'] != null
                       ? DateTime.parse(m['date_fin'])
                       : null,
      statut:        m['statut'] ?? 'Actif',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'utilisateur_id': utilisateurId,
      'banque_id':      banqueId,
      'compte_id':      compteId,
      'date_fin':       dateFin?.toIso8601String(),
      'statut':         statut,
    };
  }

  @override
  String toString() => 'Contrat[$id] Client:$utilisateurId ↔ Banque:$banqueId — $statut';
}