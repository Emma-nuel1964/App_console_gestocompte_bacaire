import 'utilisateur.dart';

class ClientEntreprise extends Utilisateur {
  String raisonSociale;
  String nomResponsable;
  String numeroRccm;

  ClientEntreprise({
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
    required this.raisonSociale,
    required this.nomResponsable,
    required this.numeroRccm,
  }) : super(typeClient: 'Entreprise');

  factory ClientEntreprise.fromMap(Map<String, dynamic> m) {
    return ClientEntreprise(
      id: m['id'],
      email: m['email'],
      motDePasse: m['mot_de_passe'],
      telephone: m['telephone'],
      banqueId: m['banque_id'],
      adresseId: m['adresse_id'],
      modePaiementId: m['mode_paiement_id'],
      typeIdentiteId: m['type_identite_id'],
      statut: m['statut'] ?? 'Actif',
      dateCreation: m['date_creation'] != null
          ? DateTime.parse(m['date_creation'])
          : null,
      raisonSociale: m['raison_sociale'],
      nomResponsable: m['nom_responsable'],
      numeroRccm: m['numero_rccm'],
    );
  }

  Map<String, dynamic> toMapSpecifique() {
    return {
      'raison_sociale': raisonSociale,
      'nom_responsable': nomResponsable,
      'numero_rccm': numeroRccm,
    };
  }

  @override
  String get nomComplet => raisonSociale;

  @override
  String toString() => 'ClientEntreprise[$id] $raisonSociale';
}
