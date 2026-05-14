import 'dart:io';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../lib/database.dart';
import '../lib/models/administrateur.dart';
import '../lib/models/banque.dart';
import '../lib/models/agent.dart';
import '../lib/models/utilisateur.dart';
import '../lib/models/clientphysique.dart';
import '../lib/models/cliententreprise.dart';
import '../lib/models/compte.dart';
import '../lib/models/transaction.dart';
import '../lib/services/auth_service.dart';
import '../lib/services/compte_service.dart';
import '../lib/services/transaction_service.dart';

// ─── Utilitaires ──────────────────────────────────────────────────────────────

String saisir(String label) {
  stdout.write('  $label : ');
  return stdin.readLineSync(encoding: utf8)?.trim() ?? '';
}

void ligne() => print('  ' + '─' * 50);
void ligneE() => print('  ' + '═' * 50);

void titre(String t) {
  print('');
  ligneE();
  print('     $t');
  ligneE();
}

void pause() {
  stdout.write('\n  Appuyez sur Entrée pour continuer...');
  stdin.readLineSync();
}

// ─── MAIN ─────────────────────────────────────────────────────────────────────

Future<void> main() async {
  titre('BANK SAS — Plateforme Bancaire');
  await Database.instance.conn;

  while (true) {
    print('');
    ligne();
    print('   MENU PRINCIPAL');
    ligne();
    print('   1. Administrateur');
    print('   2. Responsable Banque');
    print('   3. Agent');
    print('   4. Client');
    print('   0. Quitter');
    ligne();
    final choix = saisir('Votre choix');

    switch (choix) {
      case '1':
        await menuAdmin();
        break;
      case '2':
        await menuBanque();
        break;
      case '3':
        await menuAgent();
        break;
      case '4':
        await menuClient();
        break;
      case '0':
        print('\n  Au revoir ! \n');
        await Database.instance.close();
        return;
      default:
        print('\n  Choix invalide.');
    }
  }
}

// ─── MENU ADMINISTRATEUR ──────────────────────────────────────────────────────

Future<void> menuAdmin() async {
  titre('ESPACE ADMINISTRATEUR');
  final email = saisir('Login');
  final mdp = saisir('Mot de passe');

  final auth = AuthService();
  final admin = await auth.connexionAdmin(email, mdp);

  if (admin == null) {
    print('\n Identifiants incorrects.');
    pause();
    return;
  }

  print('\n   Bienvenue, ${admin.nomComplet} !');

  while (true) {
    print('');
    ligne();
    print('   MENU ADMIN');
    ligne();
    print('   1. Voir toutes les banques');
    print('   2. Activer une banque');
    print('   3. Suspendre une banque');
    print('   4. Voir tous les clients');
    print('   0. Déconnexion');
    ligne();
    final choix = saisir('Votre choix');

    switch (choix) {
      case '1':
        await adminVoirBanques();
        break;
      case '2':
        await adminActiverBanque();
        break;
      case '3':
        await adminSuspendBanque();
        break;
      case '4':
        await adminVoirClients();
        break;
      case '0':
        return;
      default:
        print('\n   Choix invalide.');
    }
  }
}

Future<void> adminVoirBanques() async {
  titre('LISTE DES BANQUES');
  final conn = await Database.instance.conn;
  final result = await conn.execute('SELECT * FROM banque');
  if (result.rows.isEmpty) {
    print('  Aucune banque enregistrée.');
  } else {
    for (final row in result.rows) {
      final b = row.assoc();
      print(
          '  [${b['id']}] ${b['raison_sociale']} — ${b['statut']} — ${b['email']}');
    }
  }
  pause();
}

Future<void> adminActiverBanque() async {
  titre('ACTIVER UNE BANQUE');
  final id = saisir('ID de la banque');
  final conn = await Database.instance.conn;
  await conn.execute(
    'UPDATE banque SET statut = "Active" WHERE id = :id',
    {'id': int.tryParse(id) ?? 0},
  );
  print('\n  Banque activée.');
  pause();
}

Future<void> adminSuspendBanque() async {
  titre('SUSPENDRE UNE BANQUE');
  final id = saisir('ID de la banque');
  final conn = await Database.instance.conn;
  await conn.execute(
    'UPDATE banque SET statut = "Suspendue" WHERE id = :id',
    {'id': int.tryParse(id) ?? 0},
  );
  print('\n Banque suspendue.');
  pause();
}

Future<void> adminVoirClients() async {
  titre('LISTE DES CLIENTS');
  final conn = await Database.instance.conn;
  final result = await conn.execute('SELECT * FROM utilisateur');
  if (result.rows.isEmpty) {
    print('  Aucun client enregistré.');
  } else {
    for (final row in result.rows) {
      final u = row.assoc();
      print(
          '  [${u['id']}] ${u['type_client']} — ${u['email']} — ${u['statut']}');
    }
  }
  pause();
}

// ─── MENU BANQUE ──────────────────────────────────────────────────────────────

Future<void> menuBanque() async {
  while (true) {
    print('');
    ligne();
    print('   ESPACE BANQUE');
    ligne();
    print('   1. Se connecter');
    print('   2. Créer un compte banque');
    print('   0. Retour');
    ligne();
    final choix = saisir('Votre choix');

    switch (choix) {
      case '1':
        await banqueConnexion();
        return;
      case '2':
        await banqueInscription();
        break;
      case '0':
        return;
      default:
        print('\n  Choix invalide.');
    }
  }
}

Future<void> banqueConnexion() async {
  titre('CONNEXION BANQUE');
  final email = saisir('Email');
  final mdp = saisir('Mot de passe');

  final auth = AuthService();
  final banque = await auth.connexionBanque(email, mdp);

  if (banque == null) {
    print('\n  Identifiants incorrects ou banque non active.');
    pause();
    return;
  }

  print('\n  Bienvenue, ${banque.raisonSociale} !');

  while (true) {
    print('');
    ligne();
    print('   MENU BANQUE — ${banque.raisonSociale}');
    ligne();
    print('   1. Voir mes agents');
    print('   2. Ajouter un agent');
    print('   3. Voir mes clients');
    print('   4. Voir les comptes');
    print('   0. Déconnexion');
    ligne();
    final choix = saisir('Votre choix');

    switch (choix) {
      case '1':
        await banqueVoirAgents(banque.id!);
        break;
      case '2':
        await banqueAjouterAgent(banque.id!);
        break;
      case '3':
        await banqueVoirClients(banque.id!);
        break;
      case '4':
        await banqueVoirComptes(banque.id!);
        break;
      case '0':
        return;
      default:
        print('\n  Choix invalide.');
    }
  }
}

Future<void> banqueInscription() async {
  titre('INSCRIPTION BANQUE');
  final conn = await Database.instance.conn;

  // Adresse
  print('\n  -- Adresse de la banque --');
  final rue = saisir('Rue');
  final ville = saisir('Ville');
  final rAddr = await conn.execute(
    'INSERT INTO adresse (rue, ville) VALUES (:r, :v)',
    {'r': rue, 'v': ville},
  );
  final adresseId = rAddr.lastInsertID.toInt();

  // Frais
  final rFrais = await conn.execute('SELECT * FROM frais_creation');
  print('\n  -- Frais d\'inscription --');
  for (final row in rFrais.rows) {
    final f = row.assoc();
    print('  [${f['id']}] ${f['montant']} FCFA — ${f['note']}');
  }
  final fraisId = saisir('Choisir le frais (ID)');

  // Infos banque
  print('\n  -- Informations banque --');
  final rs = saisir('Raison sociale');
  final email = saisir('Email');
  final mdp = saisir('Mot de passe');
  final tel = saisir('Téléphone');
  print(
      '  Catégorie : 1.Commerciale  2.Islamique  3.Coopérative  4.Microfinance');
  final catChoix = saisir('Choix');
  final categories = {
    '1': 'Commerciale',
    '2': 'Islamique',
    '3': 'Coopérative',
    '4': 'Microfinance'
  };
  final cat = categories[catChoix] ?? 'Commerciale';

  print('\n  -- Responsable --');
  final nomR = saisir('Nom responsable');
  final prenomR = saisir('Prénom responsable');

  final auth = AuthService();
  final banque = Banque(
    raisonSociale: rs,
    email: email,
    motDePasse: mdp,
    nomResponsable: nomR,
    prenomResponsable: prenomR,
    telephone: tel,
    categorie: cat,
    adresseId: adresseId,
    fraisCreationId: int.tryParse(fraisId) ?? 1,
  );

  final ok = await auth.inscrireBanque(banque);
  if (ok) {
    print('\n  Banque enregistrée ! En attente de validation par l\'admin.');
  } else {
    print('\n   Erreur lors de l\'inscription.');
  }
  pause();
}

Future<void> banqueVoirAgents(int banqueId) async {
  titre('MES AGENTS');
  final conn = await Database.instance.conn;
  final result = await conn.execute(
    'SELECT * FROM agent WHERE banque_id = :bid',
    {'bid': banqueId},
  );
  if (result.rows.isEmpty) {
    print('  Aucun agent.');
  } else {
    for (final row in result.rows) {
      final a = row.assoc();
      print(
          '  [${a['id']}] ${a['prenom']} ${a['nom']} — ${a['email']} — ${a['statut']}');
    }
  }
  pause();
}

Future<void> banqueAjouterAgent(int banqueId) async {
  titre('AJOUTER UN AGENT');
  final nom = saisir('Nom');
  final prenom = saisir('Prénom');
  final email = saisir('Email');
  final mdp = saisir('Mot de passe');
  final tel = saisir('Téléphone');

  final hash = sha256.convert(utf8.encode(mdp)).toString();
  final conn = await Database.instance.conn;
  try {
    await conn.execute(
      '''INSERT INTO agent (nom, prenom, email, mot_de_passe, telephone, banque_id)
         VALUES (:nom, :prenom, :email, :mdp, :tel, :bid)''',
      {
        'nom': nom,
        'prenom': prenom,
        'email': email,
        'mdp': hash,
        'tel': tel,
        'bid': banqueId
      },
    );
    print('\n   Agent ajouté avec succès.');
  } catch (e) {
    print('\n   Erreur : $e');
  }
  pause();
}

Future<void> banqueVoirClients(int banqueId) async {
  titre('MES CLIENTS');
  final conn = await Database.instance.conn;
  final result = await conn.execute(
    'SELECT * FROM utilisateur WHERE banque_id = :bid',
    {'bid': banqueId},
  );
  if (result.rows.isEmpty) {
    print('  Aucun client.');
  } else {
    for (final row in result.rows) {
      final u = row.assoc();
      print(
          '  [${u['id']}] ${u['type_client']} — ${u['email']} — ${u['statut']}');
    }
  }
  pause();
}

Future<void> banqueVoirComptes(int banqueId) async {
  titre('COMPTES DE MA BANQUE');
  final conn = await Database.instance.conn;
  final result = await conn.execute(
    'SELECT * FROM compte WHERE banque_id = :bid',
    {'bid': banqueId},
  );
  if (result.rows.isEmpty) {
    print('  Aucun compte.');
  } else {
    for (final row in result.rows) {
      final c = row.assoc();
      print(
          '  [${c['id']}] ${c['numero_compte']} — ${c['solde']} FCFA — ${c['statut']}');
    }
  }
  pause();
}

// ─── MENU AGENT ───────────────────────────────────────────────────────────────

Future<void> menuAgent() async {
  titre('ESPACE AGENT');
  final email = saisir('Email');
  final mdp = saisir('Mot de passe');

  final auth = AuthService();
  final agent = await auth.connexionAgent(email, mdp);

  if (agent == null) {
    print('\n   Identifiants incorrects.');
    pause();
    return;
  }

  print('\n   Bienvenue, ${agent.nomComplet} !');

  while (true) {
    print('');
    ligne();
    print('   MENU AGENT — ${agent.nomComplet}');
    ligne();
    print('   1. Créer un compte client');
    print('   2. Activer un compte');
    print('   3. Bloquer un compte');
    print('   4. Faire un dépôt');
    print('   5. Faire un retrait');
    print('   0. Déconnexion');
    ligne();
    final choix = saisir('Votre choix');

    switch (choix) {
      case '1':
        await agentCreerCompteClient(agent.banqueId);
        break;
      case '2':
        await agentActiverCompte();
        break;
      case '3':
        await agentBloquerCompte();
        break;
      case '4':
        await agentDepot();
        break;
      case '5':
        await agentRetrait();
        break;
      case '0':
        return;
      default:
        print('\n  Choix invalide.');
    }
  }
}

Future<void> agentCreerCompteClient(int banqueId) async {
  titre('CRÉER UN COMPTE CLIENT');
  final conn = await Database.instance.conn;

  // Choisir le client
  final result = await conn.execute(
    'SELECT id, email, type_client FROM utilisateur WHERE banque_id = :bid',
    {'bid': banqueId},
  );
  if (result.rows.isEmpty) {
    print('  Aucun client dans cette banque.');
    pause();
    return;
  }
  print('\n  Clients disponibles :');
  for (final row in result.rows) {
    final u = row.assoc();
    print('  [${u['id']}] ${u['email']} (${u['type_client']})');
  }
  final clientId = saisir('ID du client');

  // Choisir le type de compte
  final rTypes = await conn.execute('SELECT * FROM type_compte');
  print('\n  Types de compte :');
  for (final row in rTypes.rows) {
    final t = row.assoc();
    print('  [${t['id']}] ${t['libelle']}');
  }
  final typeId = saisir('Type de compte (ID)');

  final compteService = CompteService();
  final numero = compteService.genererNumero(banqueId);
  final compte = Compte(
    numeroCompte: numero,
    typeCompteId: int.tryParse(typeId) ?? 1,
    utilisateurId: int.tryParse(clientId) ?? 0,
    banqueId: banqueId,
    statut: 'Actif',
  );

  final ok = await compteService.creerCompte(compte);
  if (ok) {
    print('\n  Compte créé ! Numéro : $numero');
  } else {
    print('\n  Erreur lors de la création.');
  }
  pause();
}

Future<void> agentActiverCompte() async {
  titre('ACTIVER UN COMPTE');
  final id = saisir('ID du compte');
  final ok = await CompteService().activerCompte(int.tryParse(id) ?? 0);
  print(ok ? '\n  Compte activé.' : '\n   Erreur.');
  pause();
}

Future<void> agentBloquerCompte() async {
  titre('BLOQUER UN COMPTE');
  final id = saisir('ID du compte');
  final ok = await CompteService().bloquerCompte(int.tryParse(id) ?? 0);
  print(ok ? '\n   Compte bloqué.' : '\n   Erreur.');
  pause();
}

Future<void> agentDepot() async {
  titre('DÉPÔT');
  final id = saisir('ID du compte');
  final montant = saisir('Montant');
  final desc = saisir('Description (optionnel)');
  final ok = await TransactionService().depot(
    int.tryParse(id) ?? 0,
    double.tryParse(montant) ?? 0,
    desc.isEmpty ? null : desc,
  );
  print(ok ? '\n   Dépôt effectué.' : '\n  Erreur.');
  pause();
}

Future<void> agentRetrait() async {
  titre('RETRAIT');
  final id = saisir('ID du compte');
  final montant = saisir('Montant');
  final desc = saisir('Description (optionnel)');
  final ok = await TransactionService().retrait(
    int.tryParse(id) ?? 0,
    double.tryParse(montant) ?? 0,
    desc.isEmpty ? null : desc,
  );
  print(ok ? '\n   Retrait effectué.' : '\n   Erreur.');
  pause();
}

// ─── MENU CLIENT ──────────────────────────────────────────────────────────────

Future<void> menuClient() async {
  while (true) {
    print('');
    ligne();
    print('   ESPACE CLIENT');
    ligne();
    print('   1. Se connecter');
    print('   2. Créer un compte');
    print('   0. Retour');
    ligne();
    final choix = saisir('Votre choix');

    switch (choix) {
      case '1':
        await clientConnexion();
        return;
      case '2':
        await clientInscription();
        break;
      case '0':
        return;
      default:
        print('\n    Choix invalide.');
    }
  }
}

Future<void> clientConnexion() async {
  titre('CONNEXION CLIENT');
  final email = saisir('Email');
  final mdp = saisir('Mot de passe');

  final auth = AuthService();
  final client = await auth.connexionClient(email, mdp);

  if (client == null) {
    print('\n   Identifiants incorrects.');
    pause();
    return;
  }

  print('\n  Bienvenue, ${client.nomComplet} !');

  while (true) {
    print('');
    ligne();
    print('   MENU CLIENT — ${client.nomComplet}');
    ligne();
    print('   1. Voir mes comptes');
    print('   2. Consulter mon solde');
    print('   3. Faire un virement');
    print('   4. Voir mon historique');
    print('   0. Déconnexion');
    ligne();
    final choix = saisir('Votre choix');

    switch (choix) {
      case '1':
        await clientVoirComptes(client.id!);
        break;
      case '2':
        await clientSolde(client.id!);
        break;
      case '3':
        await clientVirement();
        break;
      case '4':
        await clientHistorique();
        break;
      case '0':
        return;
      default:
        print('\n    Choix invalide.');
    }
  }
}

Future<void> clientVoirComptes(int userId) async {
  titre('MES COMPTES');
  final comptes = await CompteService().getComptesClient(userId);
  if (comptes.isEmpty) {
    print('  Aucun compte.');
  } else {
    for (final c in comptes) {
      print('  [${c.id}] ${c.numeroCompte} — ${c.solde} FCFA — ${c.statut}');
    }
  }
  pause();
}

Future<void> clientSolde(int userId) async {
  titre('MON SOLDE');
  final comptes = await CompteService().getComptesClient(userId);
  if (comptes.isEmpty) {
    print('  Aucun compte.');
  } else {
    for (final c in comptes) {
      print('  ${c.numeroCompte} → ${c.solde} FCFA');
    }
  }
  pause();
}

Future<void> clientVirement() async {
  titre('VIREMENT');
  final sourceId = saisir('Numéro compte source');
  final destId = saisir('Numéro compte destination');
  final montant = saisir('Montant');
  final desc = saisir('Description (optionnel)');

  final compteService = CompteService();
  final source = await compteService.getCompteParNumero(sourceId);
  final dest = await compteService.getCompteParNumero(destId);

  if (source == null || dest == null) {
    print('\n  Compte introuvable.');
    pause();
    return;
  }

  final ok = await TransactionService().virement(
    source.id!,
    dest.id!,
    double.tryParse(montant) ?? 0,
    desc.isEmpty ? null : desc,
  );
  print(ok ? '\n  Virement effectué.' : '\n  Erreur (solde insuffisant ?).');
  pause();
}

Future<void> clientHistorique() async {
  titre('MON HISTORIQUE');
  final id = saisir('ID du compte');
  final liste = await TransactionService().getHistorique(int.tryParse(id) ?? 0);
  if (liste.isEmpty) {
    print('  Aucune transaction.');
  } else {
    for (final t in liste) {
      print(
          '  ${t.dateOperation} | ${t.typeOperation} | ${t.montant} FCFA | Solde: ${t.soldeApres} FCFA');
    }
  }
  pause();
}

Future<void> clientInscription() async {
  titre('INSCRIPTION CLIENT');
  final conn = await Database.instance.conn;

  // Choisir type
  print('  Type de client :');
  print('  1. Physique');
  print('  2. Entreprise');
  final type = saisir('Choix');

  // Choisir banque
  final rBanques = await conn
      .execute('SELECT id, raison_sociale FROM banque WHERE statut = "Active"');
  if (rBanques.rows.isEmpty) {
    print('\n Aucune banque active disponible.');
    pause();
    return;
  }
  print('\n  Banques disponibles :');
  for (final row in rBanques.rows) {
    final b = row.assoc();
    print('  [${b['id']}] ${b['raison_sociale']}');
  }
  final banqueId = saisir('Choisir une banque (ID)');

  // Infos communes
  print('\n  -- Informations personnelles --');
  final email = saisir('Email');
  final mdp = saisir('Mot de passe');
  final tel = saisir('Téléphone');

  final auth = AuthService();

  if (type == '1') {
    // Client Physique
    final nom = saisir('Nom');
    final prenom = saisir('Prénom');
    final dn = saisir('Date de naissance (AAAA-MM-JJ)');
    final nat = saisir('Nationalité');

    final client = ClientPhysique(
      email: email,
      motDePasse: mdp,
      telephone: tel,
      banqueId: int.tryParse(banqueId) ?? 0,
      nom: nom,
      prenom: prenom,
      dateNaissance: DateTime.tryParse(dn) ?? DateTime(2000),
      nationalite: nat,
    );
    final ok = await auth.inscrireClientPhysique(client);
    print(ok ? '\n  Inscription réussie !' : '\n   Erreur inscription.');
  } else {
    // Client Entreprise
    final rs = saisir('Raison sociale');
    final resp = saisir('Nom responsable');
    final rccm = saisir('Numéro RCCM');

    final client = ClientEntreprise(
      email: email,
      motDePasse: mdp,
      telephone: tel,
      banqueId: int.tryParse(banqueId) ?? 0,
      raisonSociale: rs,
      nomResponsable: resp,
      numeroRccm: rccm,
    );
    final ok = await auth.inscrireClientEntreprise(client);
    print(ok ? '\n   Inscription réussie !' : '\n  Erreur inscription.');
  }
  pause();
}
