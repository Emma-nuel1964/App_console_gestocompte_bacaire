import '../database.dart';
import '../models/transaction.dart';
import '../models/compte.dart';

class TransactionService {
  final db = Database.instance;

  // ─── DÉPÔT ───────────────────────────────────────────────────────
  Future<bool> depot(int compteId, double montant, String? description) async {
    final conn = await db.conn;
    try {
      // 1. Récupérer le solde actuel
      final r = await conn.execute(
        'SELECT solde, statut FROM compte WHERE id = :id',
        {'id': compteId},
      );
      if (r.rows.isEmpty) throw Exception('Compte introuvable');
      final row = r.rows.first.assoc();
      if (row['statut'] != 'Actif') throw Exception('Compte non actif');
      final soldeAvant = double.parse(row['solde'].toString());
      final soldeApres = soldeAvant + montant;

      // 2. Mettre à jour le solde
      await conn.execute(
        'UPDATE compte SET solde = :s WHERE id = :id',
        {'s': soldeApres, 'id': compteId},
      );

      // 3. Enregistrer la transaction
      await conn.execute(
        '''INSERT INTO transaction_bancaire
           (type_operation, montant, solde_avant, solde_apres, description, compte_source_id)
           VALUES ("Dépôt", :m, :sa, :sap, :desc, :cid)''',
        {
          'm': montant,
          'sa': soldeAvant,
          'sap': soldeApres,
          'desc': description,
          'cid': compteId,
        },
      );
      return true;
    } catch (e) {
      print('Erreur dépôt : $e');
      return false;
    }
  }

  // ─── RETRAIT ──────────────────────────────────────────────────────
  Future<bool> retrait(
      int compteId, double montant, String? description) async {
    final conn = await db.conn;
    try {
      final r = await conn.execute(
        'SELECT solde, statut FROM compte WHERE id = :id',
        {'id': compteId},
      );
      if (r.rows.isEmpty) throw Exception('Compte introuvable');
      final row = r.rows.first.assoc();
      if (row['statut'] != 'Actif') throw Exception('Compte non actif');
      final soldeAvant = double.parse(row['solde'].toString());

      if (soldeAvant < montant) throw Exception('Solde insuffisant');

      final soldeApres = soldeAvant - montant;

      await conn.execute(
        'UPDATE compte SET solde = :s WHERE id = :id',
        {'s': soldeApres, 'id': compteId},
      );

      await conn.execute(
        '''INSERT INTO transaction_bancaire
           (type_operation, montant, solde_avant, solde_apres, description, compte_source_id)
           VALUES ("Retrait", :m, :sa, :sap, :desc, :cid)''',
        {
          'm': montant,
          'sa': soldeAvant,
          'sap': soldeApres,
          'desc': description,
          'cid': compteId,
        },
      );
      return true;
    } catch (e) {
      print('Erreur retrait : $e');
      return false;
    }
  }

  // ─── VIREMENT ─────────────────────────────────────────────────────
  Future<bool> virement(int compteSourceId, int compteDestId, double montant,
      String? description) async {
    final conn = await db.conn;
    try {
      // Vérifier compte source
      final r1 = await conn.execute(
        'SELECT solde, statut FROM compte WHERE id = :id',
        {'id': compteSourceId},
      );
      if (r1.rows.isEmpty) throw Exception('Compte source introuvable');
      final rowSource = r1.rows.first.assoc();
      if (rowSource['statut'] != 'Actif')
        throw Exception('Compte source non actif');
      final soldeSource = double.parse(rowSource['solde'].toString());
      if (soldeSource < montant) throw Exception('Solde insuffisant');

      // Vérifier compte destination
      final r2 = await conn.execute(
        'SELECT solde, statut FROM compte WHERE id = :id',
        {'id': compteDestId},
      );
      if (r2.rows.isEmpty) throw Exception('Compte destination introuvable');
      final rowDest = r2.rows.first.assoc();
      if (rowDest['statut'] != 'Actif')
        throw Exception('Compte destination non actif');
      final soldeDest = double.parse(rowDest['solde'].toString());

      final nvSoldeSource = soldeSource - montant;
      final nvSoldeDest = soldeDest + montant;

      // Débiter source
      await conn.execute(
        'UPDATE compte SET solde = :s WHERE id = :id',
        {'s': nvSoldeSource, 'id': compteSourceId},
      );
      // Créditer destination
      await conn.execute(
        'UPDATE compte SET solde = :s WHERE id = :id',
        {'s': nvSoldeDest, 'id': compteDestId},
      );

      // Transaction sortante
      await conn.execute(
        '''INSERT INTO transaction_bancaire
           (type_operation, montant, solde_avant, solde_apres, description, compte_source_id, compte_dest_id)
           VALUES ("Virement sortant", :m, :sa, :sap, :desc, :csid, :cdid)''',
        {
          'm': montant,
          'sa': soldeSource,
          'sap': nvSoldeSource,
          'desc': description,
          'csid': compteSourceId,
          'cdid': compteDestId,
        },
      );
      // Transaction entrante
      await conn.execute(
        '''INSERT INTO transaction_bancaire
           (type_operation, montant, solde_avant, solde_apres, description, compte_source_id, compte_dest_id)
           VALUES ("Virement entrant", :m, :sa, :sap, :desc, :cdid, :csid)''',
        {
          'm': montant,
          'sa': soldeDest,
          'sap': nvSoldeDest,
          'desc': description,
          'cdid': compteDestId,
          'csid': compteSourceId,
        },
      );
      return true;
    } catch (e) {
      print('Erreur virement : $e');
      return false;
    }
  }

  // ─── HISTORIQUE ───────────────────────────────────────────────────
  Future<List<Transaction>> getHistorique(int compteId) async {
    final conn = await db.conn;
    final result = await conn.execute(
      '''SELECT * FROM transaction_bancaire
         WHERE compte_source_id = :id
         ORDER BY date_operation DESC''',
      {'id': compteId},
    );
    return result.rows.map((r) => Transaction.fromMap(r.assoc())).toList();
  }
}
