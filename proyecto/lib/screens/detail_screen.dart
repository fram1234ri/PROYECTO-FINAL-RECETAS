import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// Importa el paquete para mostrar imágenes de red con caché
import 'package:cached_network_image/cached_network_image.dart';
import '../models/recipe.dart';
import '../services/recipe_service.dart';

// Pantalla de detalle (Stateless porque la lógica la maneja el FutureBuilder)
class DetailScreen extends StatelessWidget {
  // Variable final para almacenar el ID de la receta a mostrar
  final String recipeId;
  // Constructor que recibe el ID
  const DetailScreen({super.key, required this.recipeId});

  @override
  Widget build(BuildContext context) {
    // Obtiene el RecipeService (listen: false porque solo lo usaremos para llamar un método)
    final recipeService = Provider.of<RecipeService>(context, listen: false);

    return Scaffold(
      // El body es un FutureBuilder porque necesitamos cargar los detalles
      body: FutureBuilder<Recipe?>(
        // Llama al método del servicio para obtener los detalles
        future: recipeService.getRecipeDetails(recipeId),
        builder: (context, snapshot) {
          // Muestra un indicador de carga mientras espera
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // Si hay un error o no se encontraron datos (receta nula)
          else if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Error al cargar la receta.'));
          }

          // Si todo salió bien, tenemos la receta
          final recipe = snapshot.data!;

          // 'CustomScrollView' permite tener una AppBar que colapsa y una lista
          return CustomScrollView(
            // 'slivers' son las partes de un CustomScrollView
            slivers: [
              // 'SliverAppBar' es una AppBar que puede cambiar de tamaño
              SliverAppBar(
                expandedHeight: 300.0, // Altura máxima (expandida)
                pinned: true, // La AppBar se queda "fijada" arriba al hacer scroll
                // 'flexibleSpace' es el contenido que se colapsa
                flexibleSpace: FlexibleSpaceBar(
                  // Título que se anima y colapsa
                  title: Text(
                    recipe.name,
                    style: const TextStyle(
                      color: Colors.white,
                      // Sombra para que el texto sea legible sobre la imagen
                      shadows: [
                        Shadow(blurRadius: 10.0, color: Colors.black)
                      ],
                    ),
                  ),
                  // Fondo de la AppBar (la imagen)
                  background: CachedNetworkImage(
                    imageUrl: recipe.imageUrl,
                    fit: BoxFit.cover, // Cubre todo el espacio
                    // Widget a mostrar mientras carga la imagen
                    placeholder: (context, url) =>
                        Container(color: Colors.grey[300]),
                    // Widget a mostrar si falla la carga de la imagen
                    errorWidget: (context, url, error) =>
                        Container(color: Colors.grey),
                  ),
                ),
                // Acciones (botones a la derecha)
                actions: [
                  // 'Consumer' escucha cambios en RecipeService
                  // Se usa aquí para que solo el ícono de corazón se redibuje
                  Consumer<RecipeService>(
                    builder: (context, service, child) {
                      // Pregunta al servicio si esta receta es favorita
                      final isFav = service.isFavorite(recipe.id);
                      // Retorna el botón de ícono
                      return IconButton(
                        icon: Icon(
                          // Cambia el ícono si es favorito o no
                          isFav ? Icons.favorite : Icons.favorite_border,
                          // Cambia el color si es favorito o no
                          color: isFav ? Colors.red : Colors.white,
                        ),
                        // Al presionarlo, llama al método 'toggleFavorite'
                        onPressed: () {
                          service.toggleFavorite(recipe.id);
                        },
                      );
                    },
                  ),
                ],
              ),
              // 'SliverToBoxAdapter' permite añadir widgets normales (no-slivers)
              SliverToBoxAdapter(
                // Contenido principal de la receta
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Categoría y Área (si existen)
                      Row(
                        children: [
                          if (recipe.category != null)
                            Chip(
                              label: Text(recipe.category!),
                              backgroundColor: Colors.orange[100],
                            ),
                          const SizedBox(width: 10),
                          if (recipe.area != null)
                            Chip(
                              label: Text(recipe.area!),
                              backgroundColor: Colors.green[100],
                            ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Título de Ingredientes
                      Text(
                        'Ingredientes',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 16),
                      // ... (spread operator) Itera sobre el mapa de ingredientes
                      ...recipe.ingredients.entries.map((entry) {
                        // 'entry.key' es el ingrediente, 'entry.value' es la medida
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Text('• ${entry.value} ${entry.key}'),
                        );
                      }),
                      const SizedBox(height: 24),

                      // Título de Preparación
                      Text(
                        'Preparación',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 16),
                      // Muestra las instrucciones
                      Text(
                        recipe.instructions ?? 'No hay instrucciones.',
                        // 'height: 1.5' añade interlineado para mejor legibilidad
                        style: const TextStyle(height: 1.5, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
