// Importamos las librerías necesarias
import 'package:flutter/material.dart'; // Widgets y UI de Flutter
import 'package:guia5_actividad2/database_helper.dart'; // Control de la base de datos SQLite
import 'package:guia5_actividad2/libros.dart'; // Modelo de datos "Libro"
import 'dart:async'; // Para usar temporizadores (Timer) y animar gradientes

// Método principal, entrada de la app
void main() {
  runApp(const MyApp()); // Lanza la aplicación
}

// Widget raíz de la aplicación
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Oculta el banner "debug"
      title: 'Actividad 2 - Hairspray', // Título interno de la app
      theme: ThemeData(
        brightness: Brightness.light, // Tema claro
        scaffoldBackgroundColor: Colors.transparent, // Fondo transparente (para gradiente)
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent, // AppBar transparente
          foregroundColor: Colors.white, // Texto blanco en AppBar
          elevation: 0, // Sin sombra
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.pink, // Color rosa llamativo
          foregroundColor: Colors.white, // Ícono blanco
        ),
      ),
      home: const MyHomePage(), // Pantalla principal
    );
  }
}

// Widget con estado: donde se maneja la BD, lista de libros y animaciones
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper(); // Manejador de BD
  final TextEditingController _editTituloLibro = TextEditingController(); // Input de texto
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>(); // Llave del formulario
  List<Libro> _items = []; // Lista de libros

  // Lista de gradientes inspirados en los colores del póster de Hairspray
  final List<List<Color>> gradients = [
    [Colors.pink.shade400, Colors.orange.shade300], // Rosa → Naranja
    [Colors.purple.shade400, Colors.cyan.shade300], // Morado → Cyan
    [Colors.yellow.shade300, Colors.pink.shade200], // Amarillo → Rosa claro
    [Colors.blue.shade300, Colors.purple.shade200], // Azul → Morado suave
  ];

  int index = 0; // índice actual del gradiente
  Alignment begin = Alignment.topLeft; // Dirección inicial
  Alignment end = Alignment.bottomRight; // Dirección final

  @override
  void initState() {
    super.initState();
    _cargarListaLibros(); // Cargamos los libros al iniciar

    // Cambiar gradiente automáticamente cada 5 segundos
    Timer.periodic(const Duration(seconds: 5), (timer) {
      setState(() {
        index = (index + 1) % gradients.length; // Cambiar al siguiente gradiente
        // Alternar dirección para hacerlo más dinámico
        begin = begin == Alignment.topLeft ? Alignment.bottomLeft : Alignment.topLeft;
        end = end == Alignment.bottomRight ? Alignment.topRight : Alignment.bottomRight;
      });
    });
  }

  // Método para cargar libros desde la BD
  Future<void> _cargarListaLibros() async {
    final items = await _databaseHelper.getItems();
    setState(() {
      _items = items;
    });
  }

  // Método para insertar nuevo libro en la BD
  void _agregarNuevoLibro() async {
    if (_formKey.currentState!.validate()) { // Validamos el formulario
      final nuevoLibro = Libro(tituloLibro: _editTituloLibro.text); // Creamos libro
      await _databaseHelper.insertLibro(nuevoLibro); // Insertamos en BD
      _editTituloLibro.clear(); // Limpiamos el campo automáticamente
      _cargarListaLibros(); // Refrescamos la lista
    }
  }

  // Mostrar formulario para agregar libros (en un AlertDialog)
  void _mostrarFormularioAgregar() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white, // Fondo blanco alegre
          title: Text(
            "Agregar libro",
            style: TextStyle(
              color: Colors.pink.shade600,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Form(
            key: _formKey,
            child: TextFormField(
              controller: _editTituloLibro, // Controlador del input
              decoration: InputDecoration(
                labelText: "Título del libro",
                labelStyle: TextStyle(color: Colors.purple.shade400),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(color: Colors.cyan.shade400, width: 2),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Ingrese un título "; // Mensaje si está vacío
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(), // Cierra el diálogo
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink.shade400, // Botón rosa fuerte
              ),
              onPressed: () {
                _agregarNuevoLibro(); // Llamamos método para guardar
                // Ojo: No cerramos el diálogo, así el campo queda vacío
                // y se pueden seguir agregando libros continuos
              },
              child: const Text("Guardar"),
            ),
          ],
        );
      },
    );
  }

  // Eliminar libro
  void _eliminarLibro(int id) async {
    await _databaseHelper.eliminar('libros', where: 'id=?', whereArgs: [id]);
    _cargarListaLibros();
  }

  // Confirmación de eliminación
  void _mostrarMensajeEliminar(int id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.pink.shade50,
          title: const Text(" Confirmar eliminación"),
          content: const Text("¿Quieres borrar este libro?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                _eliminarLibro(id);
                Navigator.of(context).pop();
              },
              child: const Text("Eliminar"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(seconds: 3), // Duración de animación del gradiente
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradients[index], // Selecciona gradiente actual
          begin: begin,
          end: end,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent, // Fondo transparente
        appBar: AppBar(
          title: const Text(" Actividad 2 - Hairspray "),
          centerTitle: true,
        ),
        body: ListView.separated(
          itemCount: _items.length, // Cantidad de libros
          separatorBuilder: (context, index) => Divider(
            color: Colors.white70,
            thickness: 1,
          ),
          itemBuilder: (context, index) {
            final libro = _items[index]; // Libro actual
            return Card(
              color: Colors.white.withOpacity(0.9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 4,
              child: ListTile(
                title: Text(
                  libro.tituloLibro,
                  style: TextStyle(
                    color: Colors.pink.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text("ID: ${libro.id}",
                    style: const TextStyle(color: Colors.black54)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () => _mostrarMensajeEliminar(libro.id!),
                ),
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _mostrarFormularioAgregar, // Abre formulario para agregar
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
