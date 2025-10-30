import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/recipe.dart';
import '../services/recipe_service.dart';
import '../widgets/recipe_card.dart'; // Importa la tarjeta de receta

// Pantalla de favoritos
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Favoritos'),
      ),
      // 'Consumer' escucha los cambios en RecipeService
      // Se redibuja si el usuario añade o quita un favorito
      body: Consumer<RecipeService>(
        builder: (context, recipeService, child) {
          // Usa un FutureBuilder para cargar los detalles de las recetas favoritas
          return FutureBuilder<List<Recipe>>(
            // Llama al método del servicio
            future: recipeService.getFavoriteRecipes(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return const Center(
                    child: Text('Error al cargar favoritos.'));
              }
              // Si la lista está vacía, muestra un mensaje (como en el PDF)
              else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Text(
                    'No tienes recetas favoritas guardadas.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                );
              }

              // Si hay datos, muestra la lista
              final recipes = snapshot.data!;
              return ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: recipes.length,
                itemBuilder: (context, index) {
                  // Usa el mismo widget de tarjeta
                  return RecipeCard(recipe: recipes[index]);
                },
              );
            },
          );
        },
      ),
    );
  }
}
