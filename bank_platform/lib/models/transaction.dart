class Transaction {
  int? id;
  String typeOperation;   // Dépôt, Retrait, Virement entrant, Virement sortant
  double montant;
  double soldeAvant;
  double soldeApres;
  String? description;
  int compteSourceId;
  int? compteDestId;
  DateTime? dateOperation;
  String statut;          // Succès, Échouée

  Transaction({
    this.id,
    required this.typeOperation,
    required this.montant,
    required this.soldeAvant,
    required this.soldeApres,
    this.description,
    required this.compteSourceId,
    this.compteDestId,
    this.dateOperation,
    this.statut = 'Succès',
  });

  factory Transaction.fromMap(Map<String, dynamic> m) {
    return Transaction(
      id:             m['id'],
      typeOperation:  m['type_operation'],
      montant:        double.parse(m['montant'].toString()),
      soldeAvant:     double.parse(m['solde_avant'].toString()),
      soldeApres:     double.parse(m['solde_apres'].toString()),
      description:    m['description'],
      compteSourceId: m['compte_source_id'],
      compteDestId:   m['compte_dest_id'],
      dateOperation:  m['date_operation'] != null
                        ? DateTime.parse(m['date_operation'])
                        : null,
      statut:         m['statut'] ?? 'Succès',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type_operation':   typeOperation,
      'montant':          montant,
      'solde_avant':      soldeAvant,
      'solde_apres':      soldeApres,
      'description':      description,
      'compte_source_id': compteSourceId,
      'compte_dest_id':   compteDestId,
      'statut':           statut,
    };
  }

  @override
  String toString() => 'Transaction[$id] $typeOperation — $montant FCFA';
}