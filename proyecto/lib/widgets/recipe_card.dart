import 'package:flutter/material.dart';
// Importa el widget de imagen con caché
import 'package:cached_network_image/cached_network_image.dart';
// Importa el modelo de datos
import '../models/recipe.dart';

// Este widget representa la tarjeta de una receta en la lista
class RecipeCard extends StatelessWidget {
  // La receta que esta tarjeta debe mostrar
  final Recipe recipe;
  const RecipeCard({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    // 'InkWell' proporciona el efecto de onda (ripple) al tocar
    return InkWell(
      onTap: () {
        // Al tocar, navega a la pantalla de detalle
        // Pasa el ID de la receta en la ruta
        Navigator.pushNamed(context, '/detail/${recipe.id}');
      },
      // 'Card' es el widget base de la tarjeta con sombra y bordes redondeados
      child: Card(
        margin: const EdgeInsets.only(bottom: 20.0), // Margen inferior
        clipBehavior: Clip.antiAlias, // Recorta el contenido (la imagen)
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0), // Bordes redondeados
        ),
        elevation: 4, // Sombra
        shadowColor: Colors.black.withAlpha(30), // Color de la sombra
        // Columna para la imagen y el texto inferior
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 'Stack' permite poner widgets uno encima de otro (imagen, gradiente, texto)
            Stack(
              alignment: Alignment.bottomLeft, // Alinea los hijos abajo a la izq.
              children: [
                // 'Hero' anima la transición de la imagen a la pantalla de detalle
                Hero(
                  // El 'tag' debe ser único. Conecta esta imagen con la de DetailScreen
                  tag: 'recipe-image-${recipe.id}',
                  // Widget de imagen de red con caché
                  child: CachedNetworkImage(
                    imageUrl: recipe.imageUrl,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover, // La imagen cubre el contenedor
                    // Muestra un contenedor gris mientras carga
                    placeholder: (context, url) => Container(
                      height: 200,
                      color: Colors.grey[300],
                    ),
                    // Muestra un ícono de error si falla la carga
                    errorWidget: (context, url, error) => Container(
                      height: 200,
                      color: Colors.grey,
                      child: const Icon(Icons.broken_image, color: Colors.white),
                    ),
                  ),
                ),
                // Contenedor para el gradiente oscuro (para legibilidad del título)
                Container(
                  height: 100,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    // Gradiente de negro (abajo) a transparente (arriba)
                    gradient: LinearGradient(
                      colors: [Colors.black, Colors.transparent],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                ),
                // Título de la receta (encima de la imagen y el gradiente)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    recipe.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      shadows: [Shadow(blurRadius: 5.0, color: Colors.black)],
                    ),
                  ),
                ),
              ],
            ),

            // Parte inferior de la tarjeta (fuera del Stack)
            Padding(
              padding: const EdgeInsets.all(16.0),
              // Fila para la categoría y el área
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Muestra la categoría solo si existe
                  if (recipe.category != null)
                    // 'Flexible' evita que el texto se desborde si es muy largo
                    Flexible(
                      child: Chip(
                        label: Text(recipe.category!),
                        backgroundColor: Colors.orange.withAlpha(50),
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      ),
                    ),
                  // Muestra el área solo si existe
                  if (recipe.area != null)
                    Flexible(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 18, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            recipe.area!,
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

