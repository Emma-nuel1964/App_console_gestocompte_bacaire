import 'utilisateur.dart';

class ClientPhysique extends Utilisateur {
  String nom;
  String? prenom;
  DateTime dateNaissance;
  String? nationalite;

  ClientPhysique({
    super.id,
    required super.email,
    required super.motDePasse,
    required super.telephone,
    required super.banqueId,
    super.adresseId,
    super.modePaiementId,
    super.typeIdentiteId,
    super.statut,
    super.dateCreation,
    required this.nom,
    this.prenom,
    required this.dateNaissance,
    this.nationalite,
  }) : super(typeClient: 'Physique');

  factory ClientPhysique.fromMap(Map<String, dynamic> m) {
    return ClientPhysique(
      id:             m['id'],
      email:          m['email'],
      motDePasse:     m['mot_de_passe'],
      telephone:      m['telephone'],
      banqueId:       m['banque_id'],
      adresseId:      m['adresse_id'],
      modePaiementId: m['mode_paiement_id'],
      typeIdentiteId: m['type_identite_id'],
      statut:         m['statut'] ?? 'Actif',
      dateCreation:   m['date_creation'] != null
                        ? DateTime.parse(m['date_creation'])
                        : null,
      nom:            m['nom'],
      prenom:         m['prenom'],
      dateNaissance:  DateTime.parse(m['date_naissance']),
      nationalite:    m['nationalite'],
    );
  }

  // Champs spécifiques à client_physique
  Map<String, dynamic> toMapSpecifique() {
    return {
      'nom':            nom,
      'prenom':         prenom,
      'date_naissance': dateNaissance.toIso8601String().substring(0, 10),
      'nationalite':    nationalite,
    };
  }

  @override
  String get nomComplet => prenom != null ? '$prenom $nom' : nom;

  @override
  String toString() => 'ClientPhysique[$id] $nomComplet';
}