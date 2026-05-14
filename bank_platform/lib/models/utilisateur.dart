// Classe abstraite — parent commun de ClientPhysique et ClientEntreprise
abstract class Utilisateur {
  int? id;
  String typeClient; // Physique ou Entreprise
  String email;
  String motDePasse;
  String telephone;
  int banqueId;
  int? adresseId;
  int? modePaiementId;
  int? typeIdentiteId;
  String statut;
  DateTime? dateCreation;

  Utilisateur({
    this.id,
    required this.typeClient,
    required this.email,
    required this.motDePasse,
    required this.telephone,
    required this.banqueId,
    this.adresseId,
    this.modePaiementId,
    this.typeIdentiteId,
    this.statut = 'Actif',
    this.dateCreation,
  });

  // Chaque sous-classe retourne son nom complet
  String get nomComplet;

  // Champs communs pour insertion dans la table utilisateur
  Map<String, dynamic> toMapBase() {
    return {
      'type_client': typeClient,
      'email': email,
      'mot_de_passe': motDePasse,
      'telephone': telephone,
      'banque_id': banqueId,
      'adresse_id': adresseId,
      'mode_paiement_id': modePaiementId,
      'type_identite_id': typeIdentiteId,
      'statut': statut,
    };
  }
}
