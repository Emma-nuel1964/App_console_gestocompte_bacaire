import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../database.dart';
import '../models/administrateur.dart';
import '../models/banque.dart';
import '../models/utilisateur.dart';
import '../models/clientphysique.dart';
import '../models/cliententreprise.dart';
import '../models/agent.dart';

class AuthService {
  final db = Database.instance;

  // ─── Hash mot de passe ────────────────────────────────────────────
  String _hash(String password) {
    final bytes  = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // ─── CONNEXION ADMINISTRATEUR ─────────────────────────────────────
  Future<Administrateur?> connexionAdmin(String login, String motDePasse) async {
    final conn   = await db.conn;
    final result = await conn.execute(
      'SELECT * FROM administrateur WHERE login = :login AND mot_de_passe = :mdp',
      {'login': login, 'mdp': _hash(motDePasse)},
    );
    if (result.rows.isEmpty) return null;
    final row = result.rows.first.assoc();
    return Administrateur.fromMap(row);
  }

  // ─── CONNEXION BANQUE (responsable) ───────────────────────────────
  Future<Banque?> connexionBanque(String email, String motDePasse) async {
    final conn   = await db.conn;
    final result = await conn.execute(
      'SELECT * FROM banque WHERE email = :email AND mot_de_passe = :mdp AND statut = "Active"',
      {'email': email, 'mdp': _hash(motDePasse)},
    );
    if (result.rows.isEmpty) return null;
    final row = result.rows.first.assoc();
    return Banque.fromMap(row);
  }

  // ─── CONNEXION AGENT ──────────────────────────────────────────────
  Future<Agent?> connexionAgent(String email, String motDePasse) async {
    final conn   = await db.conn;
    final result = await conn.execute(
      'SELECT * FROM agent WHERE email = :email AND mot_de_passe = :mdp AND statut = "Actif"',
      {'email': email, 'mdp': _hash(motDePasse)},
    );
    if (result.rows.isEmpty) return null;
    final row = result.rows.first.assoc();
    return Agent.fromMap(row);
  }

  // ─── CONNEXION CLIENT ─────────────────────────────────────────────
  Future<Utilisateur?> connexionClient(String email, String motDePasse) async {
    final conn   = await db.conn;
    final result = await conn.execute(
      'SELECT * FROM utilisateur WHERE email = :email AND mot_de_passe = :mdp AND statut = "Actif"',
      {'email': email, 'mdp': _hash(motDePasse)},
    );
    if (result.rows.isEmpty) return null;
    final row = result.rows.first.assoc();

    if (row['type_client'] == 'Physique') {
      final r2 = await conn.execute(
        'SELECT * FROM utilisateur u JOIN client_physique cp ON u.id = cp.id WHERE u.id = :id',
        {'id': row['id']},
      );
      return ClientPhysique.fromMap(r2.rows.first.assoc());
    } else {
      final r2 = await conn.execute(
        'SELECT * FROM utilisateur u JOIN client_entreprise ce ON u.id = ce.id WHERE u.id = :id',
        {'id': row['id']},
      );
      return ClientEntreprise.fromMap(r2.rows.first.assoc());
    }
  }

  // ─── INSCRIPTION CLIENT PHYSIQUE ──────────────────────────────────
  Future<bool> inscrireClientPhysique(ClientPhysique client) async {
    final conn = await db.conn;
    try {
      // 1. Insérer dans utilisateur
      final r = await conn.execute(
        '''INSERT INTO utilisateur
           (type_client, email, mot_de_passe, telephone, banque_id, adresse_id, mode_paiement_id, type_identite_id)
           VALUES (:tc, :email, :mdp, :tel, :bid, :aid, :mpid, :tiid)''',
        {
          'tc':   'Physique',
          'email': client.email,
          'mdp':   _hash(client.motDePasse),
          'tel':   client.telephone,
          'bid':   client.banqueId,
          'aid':   client.adresseId,
          'mpid':  client.modePaiementId,
          'tiid':  client.typeIdentiteId,
        },
      );
      final userId = r.lastInsertID.toInt();

      // 2. Insérer dans client_physique
      await conn.execute(
        '''INSERT INTO client_physique (id, nom, prenom, date_naissance, nationalite)
           VALUES (:id, :nom, :prenom, :dn, :nat)''',
        {
          'id':     userId,
          'nom':    client.nom,
          'prenom': client.prenom,
          'dn':     client.dateNaissance.toIso8601String().substring(0, 10),
          'nat':    client.nationalite,
        },
      );
      return true;
    } catch (e) {
      print('Erreur inscription client physique : $e');
      return false;
    }
  }

  // ─── INSCRIPTION CLIENT ENTREPRISE ────────────────────────────────
  Future<bool> inscrireClientEntreprise(ClientEntreprise client) async {
    final conn = await db.conn;
    try {
      final r = await conn.execute(
        '''INSERT INTO utilisateur
           (type_client, email, mot_de_passe, telephone, banque_id, adresse_id, mode_paiement_id, type_identite_id)
           VALUES (:tc, :email, :mdp, :tel, :bid, :aid, :mpid, :tiid)''',
        {
          'tc':   'Entreprise',
          'email': client.email,
          'mdp':   _hash(client.motDePasse),
          'tel':   client.telephone,
          'bid':   client.banqueId,
          'aid':   client.adresseId,
          'mpid':  client.modePaiementId,
          'tiid':  client.typeIdentiteId,
        },
      );
      final userId = r.lastInsertID.toInt();

      await conn.execute(
        '''INSERT INTO client_entreprise (id, raison_sociale, nom_responsable, numero_rccm)
           VALUES (:id, :rs, :nr, :rccm)''',
        {
          'id':   userId,
          'rs':   client.raisonSociale,
          'nr':   client.nomResponsable,
          'rccm': client.numeroRccm,
        },
      );
      return true;
    } catch (e) {
      print('Erreur inscription client entreprise : $e');
      return false;
    }
  }

  // ─── INSCRIPTION BANQUE ───────────────────────────────────────────
  Future<bool> inscrireBanque(Banque banque) async {
    final conn = await db.conn;
    try {
      await conn.execute(
        '''INSERT INTO banque
           (raison_sociale, email, mot_de_passe, nom_responsable, prenom_responsable,
            telephone, categorie, adresse_id, frais_creation_id)
           VALUES (:rs, :email, :mdp, :nr, :pr, :tel, :cat, :aid, :fid)''',
        {
          'rs':    banque.raisonSociale,
          'email': banque.email,
          'mdp':   _hash(banque.motDePasse),
          'nr':    banque.nomResponsable,
          'pr':    banque.prenomResponsable,
          'tel':   banque.telephone,
          'cat':   banque.categorie,
          'aid':   banque.adresseId,
          'fid':   banque.fraisCreationId,
        },
      );
      return true;
    } catch (e) {
      print('Erreur inscription banque : $e');
      return false;
    }
  }
}