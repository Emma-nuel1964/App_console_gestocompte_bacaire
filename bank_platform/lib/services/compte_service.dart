import '../database.dart';
import '../models/compte.dart';

class CompteService {
  final db = Database.instance;

  // ─── Créer un compte ──────────────────────────────────────────────
  Future<bool> creerCompte(Compte compte) async {
    final conn = await db.conn;
    try {
      await conn.execute(
        '''INSERT INTO compte (numero_compte, solde, type_compte_id, utilisateur_id, banque_id, statut)
           VALUES (:nc, :solde, :tcid, :uid, :bid, :statut)''',
        {
          'nc':     compte.numeroCompte,
          'solde':  compte.solde,
          'tcid':   compte.typeCompteId,
          'uid':    compte.utilisateurId,
          'bid':    compte.banqueId,
          'statut': compte.statut,
        },
      );
      return true;
    } catch (e) {
      print('Erreur création compte : $e');
      return false;
    }
  }

  // ─── Obtenir les comptes d'un client ──────────────────────────────
  Future<List<Compte>> getComptesClient(int utilisateurId) async {
    final conn   = await db.conn;
    final result = await conn.execute(
      'SELECT * FROM compte WHERE utilisateur_id = :uid',
      {'uid': utilisateurId},
    );
    return result.rows.map((r) => Compte.fromMap(r.assoc())).toList();
  }

  // ─── Obtenir un compte par son numéro ─────────────────────────────
  Future<Compte?> getCompteParNumero(String numero) async {
    final conn   = await db.conn;
    final result = await conn.execute(
      'SELECT * FROM compte WHERE numero_compte = :nc',
      {'nc': numero},
    );
    if (result.rows.isEmpty) return null;
    return Compte.fromMap(result.rows.first.assoc());
  }

  // ─── Consulter le solde ───────────────────────────────────────────
  Future<double?> getSolde(int compteId) async {
    final conn   = await db.conn;
    final result = await conn.execute(
      'SELECT solde FROM compte WHERE id = :id',
      {'id': compteId},
    );
    if (result.rows.isEmpty) return null;
    return double.parse(result.rows.first.assoc()['solde'].toString());
  }

  // ─── Activer un compte (par agent/admin) ──────────────────────────
  Future<bool> activerCompte(int compteId) async {
    final conn = await db.conn;
    try {
      await conn.execute(
        'UPDATE compte SET statut = "Actif" WHERE id = :id',
        {'id': compteId},
      );
      return true;
    } catch (e) {
      print('Erreur activation compte : $e');
      return false;
    }
  }

  // ─── Bloquer un compte ────────────────────────────────────────────
  Future<bool> bloquerCompte(int compteId) async {
    final conn = await db.conn;
    try {
      await conn.execute(
        'UPDATE compte SET statut = "Bloqué" WHERE id = :id',
        {'id': compteId},
      );
      return true;
    } catch (e) {
      print('Erreur blocage compte : $e');
      return false;
    }
  }

  // ─── Générer un numéro de compte unique ───────────────────────────
  String genererNumero(int banqueId) {
    final ts = DateTime.now().millisecondsSinceEpoch.toString().substring(5);
    return 'BK$banqueId-$ts';
  }
}