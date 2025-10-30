// Importa paquetes de Flutter
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Importa archivos locales
import '../models/recipe.dart';
import '../services/recipe_service.dart';
import '../widgets/recipe_card.dart'; // Importa el widget de tarjeta de receta

// Pantalla de inicio (Stateful porque carga datos)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Variable para almacenar el 'Future' que cargará las recetas
  late Future<List<Recipe>> _initialRecipes;

  // 'initState' se llama una vez cuando el widget se inserta en el árbol
  @override
  void initState() {
    super.initState();
    // Inicia la carga de recetas
    // 'Provider.of' obtiene el RecipeService
    // 'listen: false' es importante en initState, solo queremos llamar al método, no escuchar cambios
    _initialRecipes =
        Provider.of<RecipeService>(context, listen: false).getInitialRecipes();
  }

  // Función para navegar a la pantalla de búsqueda
  void _navigateToSearch() {
    // Usa la navegación por nombre definida en main.dart
    Navigator.pushNamed(context, '/search');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Barra superior de la app
      appBar: AppBar(
        // Título
        title: const Text(
          'RecipeNow',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        // Acciones a la derecha de la barra
        actions: [
          // Botón de ícono
          IconButton(
            icon: const Icon(Icons.search), // Ícono de búsqueda
            onPressed: _navigateToSearch, // Llama a la función de navegación
          ),
        ],
      ),
      // Cuerpo de la pantalla
      // 'SingleChildScrollView' permite hacer scroll si el contenido es muy largo
      body: SingleChildScrollView(
        // Añade padding (relleno) alrededor del contenido
        padding: const EdgeInsets.all(16.0),
        // 'Column' organiza sus hijos verticalmente
        child: Column(
          // Alinea el contenido a la izquierda
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Falsa barra de búsqueda (como en el mockup)
            // 'GestureDetector' detecta toques
            GestureDetector(
              onTap: _navigateToSearch, // Al tocar, navega a la búsqueda
              // 'Container' es un widget de caja para estilizar
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[200], // Fondo gris claro
                  borderRadius:
                      BorderRadius.circular(30.0), // Bordes redondeados
                ),
                // 'Row' organiza sus hijos horizontalmente
                child: const Row(
                  children: [
                    Icon(Icons.search, color: Colors.grey), // Ícono
                    SizedBox(width: 10), // Espacio
                    Text('Buscar recetas',
                        style: TextStyle(color: Colors.grey)), // Texto
                  ],
                ),
              ),
            ),
            // Espacio vertical
            const SizedBox(height: 24),

            // Título de la sección
            const Text(
              'Recetas Destacadas',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // 'FutureBuilder' construye la UI basado en un Future
            FutureBuilder<List<Recipe>>(
              future: _initialRecipes, // El Future que estamos esperando
              // 'builder' es la función que construye la UI
              builder: (context, snapshot) {
                // 'snapshot' contiene el estado del Future

                // Si está cargando, muestra un indicador de progreso
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                // Si hubo un error
                else if (snapshot.hasError) {
                  return Center(
                      child: Text('Error al cargar recetas: ${snapshot.error}'));
                }
                // Si no tiene datos o la lista está vacía
                else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No se encontraron recetas.'));
                }

                // Si todo salió bien, 'snapshot.data' contiene la lista de recetas
                final recipes = snapshot.data!;

                // 'ListView.builder' crea una lista de widgets dinámicamente
                return ListView.builder(
                  // 'NeverScrollableScrollPhysics' deshabilita el scroll de esta lista
                  // (porque ya tenemos el scroll principal del SingleChildScrollView)
                  physics: const NeverScrollableScrollPhysics(),
                  // 'shrinkWrap: true' hace que la lista ocupe solo el espacio necesario
                  shrinkWrap: true,
                  // Número de ítems en la lista
                  itemCount: recipes.length,
                  // Función que construye cada ítem de la lista
                  itemBuilder: (context, index) {
                    final recipe = recipes[index];
                    // Retorna el widget de tarjeta de receta
                    return RecipeCard(recipe: recipe);
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
