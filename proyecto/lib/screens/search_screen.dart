import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/recipe.dart';
import '../services/recipe_service.dart';
import '../widgets/category_chip.dart'; // Importa el widget de chip
import '../widgets/recipe_card.dart'; // Importa el widget de tarjeta

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  // Controlador para el campo de texto de búsqueda
  final TextEditingController _searchController = TextEditingController();
  // Future para almacenar los resultados de la búsqueda
  Future<List<Recipe>>? _searchFuture;
  // Variable para guardar la categoría seleccionada
  String _selectedCategoryLabel = 'Todas';

  // Mapa que traduce los nombres en español (UI) a los valores de la API (Inglés)
  final Map<String, String> _categories = {
    'Todas': 'Todas', // Caso especial para limpiar el filtro
    'Plato Principal': 'Beef', // 'Beef' es una categoría en la API
    'Postre': 'Dessert',
    'Ensalada': 'Salad',
    'Pasta': 'Pasta',
    'Pollo': 'Chicken',
  };

  @override
  void initState() {
    super.initState();
    // Inicializa el Future con una lista vacía para no mostrar error
    _searchFuture = Future.value([]);
  }

  // Función que llama al servicio para buscar
  void _performSearch(String query) {
    // Obtiene el valor de la API (ej: 'Beef') usando el label (ej: 'Plato Principal')
    final apiCategory = _categories[_selectedCategoryLabel]!;

    // Si no hay texto y la categoría es 'Todas', muestra lista vacía
    if (query.isEmpty && apiCategory == 'Todas') {
      setState(() {
        _searchFuture = Future.value([]);
      });
      return;
    }

    // Obtiene el servicio
    final service = Provider.of<RecipeService>(context, listen: false);

    // Actualiza el estado para que el FutureBuilder se reconstruya
    setState(() {
      // Si la categoría NO es 'Todas', busca por categoría
      if (apiCategory != 'Todas') {
        _searchFuture = service.searchByCategory(apiCategory);
      } else {
        // Si la categoría es 'Todas', busca por el texto (query)
        _searchFuture = service.searchRecipes(query);
      }
    });
  }

  // Función que se llama al tocar un chip de categoría
  void _onCategorySelected(String categoryLabel) {
    setState(() {
      // Actualiza la categoría seleccionada
      _selectedCategoryLabel = categoryLabel;
      // Limpia el campo de texto
      _searchController.clear();
    });
    // Inicia la búsqueda (con query vacía) para la categoría seleccionada
    _performSearch('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar Recetas'),
      ),
      // Columna para organizar la barra, los chips y los resultados
      body: Column(
        children: [
          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.all(16.0),
            // Campo de texto
            child: TextField(
              controller: _searchController, // Asigna el controlador
              autofocus: true, // Pone el foco automáticamente en este campo
              decoration: InputDecoration(
                hintText: 'Buscar recetas...', // Texto de ayuda
                prefixIcon: const Icon(Icons.search), // Ícono a la izquierda
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none, // Sin borde
                ),
                filled: true, // Con fondo de color
                fillColor: Colors.grey[200], // Color de fondo
              ),
              // 'onChanged' se llama cada vez que el texto cambia
              onChanged: (value) {
                // Si el usuario escribe, reseteamos la categoría a 'Todas'
                if (_selectedCategoryLabel != 'Todas') {
                  setState(() {
                    _selectedCategoryLabel = 'Todas';
                  });
                }
                // Realiza la búsqueda con el nuevo texto
                _performSearch(value);
              },
            ),
          ),

          // Chips de categorías
          // 'SizedBox' para darle una altura fija a la lista
          SizedBox(
            height: 50,
            // 'ListView' horizontal para los chips
            child: ListView.builder(
              scrollDirection: Axis.horizontal, // Dirección del scroll
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length, // Número de categorías
              itemBuilder: (context, index) {
                // Obtiene el nombre del label (ej: 'Plato Principal')
                final categoryLabel = _categories.keys.elementAt(index);
                // Retorna el widget CategoryChip
                return CategoryChip(
                  label: categoryLabel,
                  isSelected: categoryLabel == _selectedCategoryLabel,
                  onTap: () => _onCategorySelected(categoryLabel),
                );
              },
            ),
          ),

          // Lista de resultados
          // 'Expanded' hace que este widget ocupe todo el espacio restante
          Expanded(
            child: FutureBuilder<List<Recipe>>(
              future: _searchFuture, // Escucha el Future de la búsqueda
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return const Center(
                      child: Text('Error al realizar la búsqueda.'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  // Si no hay resultados, muestra un mensaje
                  return const Center(child: Text('No se encontraron recetas.'));
                }

                // Si hay resultados, los muestra en una lista
                final recipes = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: recipes.length,
                  itemBuilder: (context, index) {
                    // Usa el mismo RecipeCard de la pantalla de inicio
                    return RecipeCard(recipe: recipes[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
