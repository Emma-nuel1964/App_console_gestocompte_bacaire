import 'package:mysql_client/mysql_client.dart';

class Database {
  static Database? _instance;
  static MySQLConnection? _connection;

  Database._();

  static Database get instance {
    _instance ??= Database._();
    return _instance!;
  }

  Future<MySQLConnection> get conn async {
    if (_connection == null || !_connection!.connected) {
      _connection = await MySQLConnection.createConnection(
        host: '127.0.0.1', // ← change localhost par 127.0.0.1
        port: 3306,
        userName: 'bankuser',
        password: 'bank1234',
        databaseName: 'bank_platform',
        secure: false,
      );
      await _connection!.connect();
      print(' Connecté à MySQL');
    }
    return _connection!;
  }

  Future<void> close() async {
    await _connection?.close();
    print(' Connexion fermée');
  }
}
