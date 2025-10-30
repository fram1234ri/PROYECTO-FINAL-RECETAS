import 'package:flutter/material.dart';

// Este widget representa un solo chip de categoría (ej: "Postre")

class CategoryChip extends StatelessWidget {
  // Propiedades que recibe el widget
  final String label; // El texto a mostrar (ej: "Postre")
  final bool isSelected; // Si el chip está seleccionado o no
  final VoidCallback onTap; // La función a llamar cuando se toca

  // Constructor
  const CategoryChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // 'Padding' para añadir espacio a la derecha de cada chip
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      // 'ActionChip' es un chip que ejecuta una acción al tocarse
      child: ActionChip(
        // Texto del chip
        label: Text(label),
        // Función que se ejecuta al presionar
        onPressed: onTap,
        // Color de fondo: Naranja si está seleccionado, gris si no
        backgroundColor:
            isSelected ? Theme.of(context).primaryColor : Colors.grey[200],
        // Estilo del texto: Blanco si está seleccionado, negro si no
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black,
        ),
      ),
    );
  }
}

