// Modelo que representa un libro en nuestra aplicación
class Libro {
  int? id; // ID único del libro (lo asigna la BD automáticamente)
  String tituloLibro; // El nombre o título del libro

  // Constructor: el id es opcional porque se autogenera
  Libro({this.id, required this.tituloLibro});

  // Convierte el objeto Libro en un mapa (clave-valor)
  // Esto es necesario para insertar/actualizar datos en SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tituloLibro': tituloLibro,
    };
  }
}
