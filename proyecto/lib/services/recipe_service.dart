// Importa 'dart:convert' para poder codificar y decodificar JSON
import 'dart:convert';
// Importa widgets de Flutter (necesario para ChangeNotifier)
import 'package:flutter/material.dart';
// Importa la biblioteca de http para hacer llamadas a la API
import 'package:http/http.dart' as http;
// Importa el modelo de datos de Receta
import '../models/recipe.dart';
// Importa SharedPreferences para guardar datos locales
// ¡ESTA LÍNEA ESTÁ CORREGIDA! (era package://)
import 'package:shared_preferences/shared_preferences.dart';

// La clase RecipeService maneja toda la lógica de negocio y datos
// Extiende ChangeNotifier para poder "notificar" a los widgets cuando hay cambios
class RecipeService extends ChangeNotifier {
  // URL base de la API TheMealDB
  final String _baseUrl = 'https://www.themealdb.com/api/json/v1/1/';
  
  // Lista para guardar los IDs de las recetas favoritas
  List<String> _favoriteRecipeIds = [];
  // Booleano para guardar el estado del modo oscuro
  bool _isDarkMode = false;

  // --- Getters Públicos ---
  // Getter para que los widgets puedan leer la lista de favoritos
  List<String> get favoriteRecipeIds => _favoriteRecipeIds;
  // Getter para que los widgets puedan saber si el modo oscuro está activo
  bool get isDarkMode => _isDarkMode;

  // Constructor: se llama automáticamente cuando se crea RecipeService
  RecipeService() {
    _loadPreferences(); // Carga las preferencias guardadas al iniciar la app
  }

  // Carga todas las preferencias (favoritos Y modo oscuro)
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    // Carga la lista de favoritos, o una lista vacía si no hay nada
    _favoriteRecipeIds = prefs.getStringList('favorites') ?? [];
    // Carga el estado del modo oscuro, o 'false' (claro) si no hay nada
    _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    // Notifica a todos los widgets que escuchan para que se actualicen
    notifyListeners();
  }

  // --- Lógica de Favoritos ---

  // Guarda la lista actual de favoritos en SharedPreferences
  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', _favoriteRecipeIds);
  }

  // Verifica si una receta (por su ID) está en la lista de favoritos
  bool isFavorite(String id) {
    return _favoriteRecipeIds.contains(id);
  }

  // Añade o quita una receta de favoritos
  void toggleFavorite(String id) {
    if (isFavorite(id)) {
      _favoriteRecipeIds.remove(id); // Si ya es favorito, lo quita
    } else {
      _favoriteRecipeIds.add(id); // Si no es favorito, lo añade
    }
    _saveFavorites(); // Guarda la lista actualizada en el teléfono
    notifyListeners(); // Notifica a los widgets para que se redibujen
  }

  // Obtiene la lista completa de objetos Recipe que son favoritos
  Future<List<Recipe>> getFavoriteRecipes() async {
    List<Recipe> favoriteRecipes = [];
    // Itera sobre cada ID guardado en la lista de favoritos
    for (String id in _favoriteRecipeIds) {
      // Llama a la API para obtener los detalles completos de esa receta
      final recipe = await getRecipeDetails(id);
      if (recipe != null) {
        recipe.isFavorite = true; // Asegura que esté marcado como favorito
        favoriteRecipes.add(recipe); // Añade la receta a la lista
      }
    }
    return favoriteRecipes; // Devuelve la lista de recetas completas
  }

  // --- Lógica de Modo Oscuro ---

  // Guarda el estado del modo oscuro en SharedPreferences
  Future<void> _saveDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode);
  }

  // Cambia el estado del modo oscuro
  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode; // Invierte el valor actual (true -> false, false -> true)
    _saveDarkMode(); // Guarda el nuevo valor en el teléfono
    notifyListeners(); // Notifica a los widgets para que cambien de tema
  }


  // --- Llamadas a la API TheMealDB ---

  // Obtiene una lista de recetas aleatorias para la pantalla de inicio
  Future<List<Recipe>> getInitialRecipes() async {
    List<Recipe> recipes = [];
    try {
      // Pide 10 recetas aleatorias (una por una, ya que la API no permite más)
      for (int i = 0; i < 10; i++) {
        final response = await http.get(Uri.parse('${_baseUrl}random.php'));
        if (response.statusCode == 200) { // Si la llamada fue exitosa
          final data = json.decode(response.body); // Decodifica la respuesta JSON
          if (data['meals'] != null) {
            // Añade la receta a la lista usando el constructor de detalle
            recipes.add(Recipe.fromDetailJson(data['meals'][0]));
          }
        }
      }
      return recipes; // Devuelve la lista de 10 recetas
    } catch (e) {
      debugPrint('Error en getInitialRecipes: $e'); // Imprime error en la consola
      return []; // Devuelve lista vacía en caso de error
    }
  }

  // Busca recetas por nombre (query)
  Future<List<Recipe>> searchRecipes(String query) async {
    try {
      final response =
          await http.get(Uri.parse('${_baseUrl}search.php?s=$query'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['meals'] == null) return []; // Si no hay resultados, devuelve lista vacía
        // Convierte la lista de JSON en una lista de objetos Recipe
        List<Recipe> recipes = (data['meals'] as List)
            .map((json) => Recipe.fromJsonList(json))
            .toList();
        return recipes;
      }
      return [];
    } catch (e) {
      debugPrint('Error en searchRecipes: $e');
      return [];
    }
  }

  // Busca recetas por categoría
  Future<List<Recipe>> searchByCategory(String category) async {
    try {
      final response =
          await http.get(Uri.parse('${_baseUrl}filter.php?c=$category'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['meals'] == null) return [];
        List<Recipe> recipes = (data['meals'] as List)
            .map((json) => Recipe.fromJsonList(json))
            .toList();
        return recipes;
      }
      return [];
    } catch (e) {
      debugPrint('Error en searchByCategory: $e');
      return [];
    }
  }

  // Obtiene los detalles completos de una sola receta por su ID
  Future<Recipe?> getRecipeDetails(String id) async {
    try {
      final response = await http.get(Uri.parse('${_baseUrl}lookup.php?i=$id'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['meals'] != null) {
          // Crea el objeto Recipe desde el JSON de detalle
          final recipe = Recipe.fromDetailJson(data['meals'][0]);
          // Verifica si esta receta está en nuestra lista local de favoritos
          recipe.isFavorite = isFavorite(recipe.id);
          return recipe; // Devuelve la receta completa
        }
      }
      return null; // Devuelve nulo si no se encontró la receta
    } catch (e) {
      debugPrint('Error en getRecipeDetails: $e');
      return null;
    }
  }
}

