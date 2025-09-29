// Importamos librerías necesarias
import 'package:guia5_actividad2/libros.dart'; // Modelo de datos Libro
import 'package:sqflite/sqflite.dart'; // Manejo de SQLite
import 'package:path/path.dart'; // Para construir rutas de la BD

// Clase que maneja la conexión y operaciones en la base de datos
class DatabaseHelper {
  // Patrón Singleton → asegura que solo exista una instancia de esta clase
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance; // Devuelve siempre la misma instancia

  static Database? _dataBase; // Aquí se guardará la conexión a la BD
  DatabaseHelper._internal(); // Constructor privado (solo se llama internamente)

  // Getter para obtener la BD, si no existe la crea
  Future<Database> get database async {
    if (_dataBase != null) return _dataBase!; // Si ya existe, la devuelve
    _dataBase = await _initDatabase(); // Si no existe, la inicializa
    return _dataBase!;
  }

  // Inicializa la base de datos (si no existe, la crea)
  Future<Database> _initDatabase() async {
    // Ruta donde se guardará la base de datos en el dispositivo
    String path = join(await getDatabasesPath(), 'bdlibros.db');

    // Abre o crea la BD
    return await openDatabase(
      path,
      onCreate: (db, version) {
        // Se ejecuta solo la primera vez que se crea la BD
        return db.execute(
          "CREATE TABLE libros(id INTEGER PRIMARY KEY AUTOINCREMENT, tituloLibro TEXT)",
        );
      },
      version: 1, // versión de la base de datos
    );
  }

  // Insertar un libro en la tabla
  Future<void> insertLibro(Libro item) async {
    final db = await database; // obtenemos la conexión
    await db.insert(
      'libros', // nombre de la tabla
      item.toMap(), // convertimos el objeto Libro en un mapa
      conflictAlgorithm: ConflictAlgorithm.replace, // si hay conflicto, reemplaza
    );
  }

  // Obtener todos los libros guardados
  Future<List<Libro>> getItems() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('libros');
    // Convertimos cada fila de la BD a un objeto Libro
    return List.generate(maps.length, (i) {
      return Libro(id: maps[i]['id'], tituloLibro: maps[i]['tituloLibro']);
    });
  }

  // Eliminar un libro por ID
  Future<int> eliminar(String table,
      {String? where, List<Object?>? whereArgs}) async {
    final db = await database;
    return await db.delete(table, where: where, whereArgs: whereArgs);
  }

  // Actualizar un libro por ID
  Future<int> actualizar(String table, Map<String, dynamic> values,
      {String? where, List<Object?>? whereArgs}) async {
    final db = await database;
    return await db.update(table, values, where: where, whereArgs: whereArgs);
  }
}
