// Importa los widgets de Material Design
import 'package:flutter/material.dart';
// Importa el 'provider' para poder acceder al RecipeService
import 'package:provider/provider.dart';
// Importa el RecipeService para poder llamar a sus funciones
import '../services/recipe_service.dart';

// Este widget principal ahora es 'Stateless' (sin estado propio)
// Solo construye la estructura base de la pantalla (AppBar y Body)
class ProfileScreen extends StatelessWidget {
  // Constructor
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // La estructura base de la pantalla
    return Scaffold(
      // Barra superior
      appBar: AppBar(
        title: const Text('Mi Perfil'),
      ),
      // Usamos SingleChildScrollView para que la pantalla haga scroll si es necesario
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0), // Relleno para toda la pantalla
        // El contenido real está en un widget separado
        // Esto se hace para manejar limpiamente el estado del switch de notificaciones
        child: _ProfileContent(),
      ),
    );
  }
}

// Creamos un StatefulWidget INTERNO
// Este widget SÍ tiene estado, pero solo para el switch de 'Notificaciones'
// El estado de 'Modo Oscuro' se maneja globalmente por el Provider
class _ProfileContent extends StatefulWidget {
  @override
  _ProfileContentState createState() => _ProfileContentState();
}

class _ProfileContentState extends State<_ProfileContent> {
  // El estado de 'notificaciones' SÍ es local de esta pantalla
  bool _notifications = true;

  @override
  Widget build(BuildContext context) {
    // Obtenemos el service de dos maneras:
    // 1. 'context.watch' hace que este widget se redibuje si 'isDarkMode' cambia
    final recipeService = context.watch<RecipeService>();
    // 2. 'context.read' solo obtiene el servicio para llamar funciones (no redibuja)
    final recipeServiceRead = context.read<RecipeService>();

    // Columna que organiza todo verticalmente
    return Column(
      children: [
        // Avatar (círculo)
        const CircleAvatar(
          radius: 50, // Radio del círculo
          backgroundColor: Color(0xFFE6E0F8), // Color lila del mockup
          child: Icon(
            Icons.person,
            size: 60,
            color: Color(0xFFB3A1F5),
          ),
        ),
        const SizedBox(height: 16), // Espacio vertical

        // Texto con el nombre del estudiante
        const Text(
          'Freddy Andrade',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 32), // Más espacio vertical

        // --- Sección Configuración ---
        _buildSectionTitle('Configuración'),

        // Fila con un switch para Notificaciones
        SwitchListTile(
          title: const Text('Notificaciones'), // Texto
          secondary: const Icon(Icons.notifications_none), // Ícono
          value: _notifications, // Usa el estado local '_notifications'
          onChanged: (bool value) {
            // Actualiza el estado local (solo de este widget)
            setState(() {
              _notifications = value;
            });
          },
        ),

        // --- Switch de Modo Oscuro ---
        SwitchListTile(
          title: const Text('Modo oscuro'), // Texto
          secondary:
              const Icon(Icons.dark_mode_outlined), // Ícono
          // 1. Lee el valor directamente del 'recipeService' que está "observando"
          value: recipeService.isDarkMode,
          // 2. Llama a la función 'toggleDarkMode' del 'recipeService'
          onChanged: (bool value) {
            // Usamos 'recipeServiceRead' porque estamos en un callback
            // Esto solo llama a la función, no necesita redibujar
            recipeServiceRead.toggleDarkMode();
          },
        ),
        // --- Fin de Switch Modo Oscuro ---

        // Fila para Idioma (estática)
        ListTile(
          leading: const Icon(Icons.language), // Ícono
          title: const Text('Idioma'), // Texto
          trailing: const Row(
            mainAxisSize: MainAxisSize.min, // Ocupa el mínimo espacio
            children: [
              Text('Español', style: TextStyle(color: Colors.grey)),
              Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
          onTap: () {
            // No hace nada por ahora
          },
        ),
        const SizedBox(height: 24), // Espacio

        // --- Sección Acerca de ---
        _buildSectionTitle('Acerca de'),

        // Fila para Versión (estática)
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('Versión'),
          trailing:
              const Text('1.0.0', style: TextStyle(color: Colors.grey)),
          onTap: () {},
        ),

        // Fila para Calificar (estática)
        ListTile(
          leading: const Icon(Icons.star_border),
          title: const Text('Calificar aplicación'),
          onTap: () {},
        ),
      ],
    );
  }

  // Una función 'helper' para no repetir código
  // Construye los títulos grises de las secciones
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, bottom: 8.0, top: 16.0),
      // Align fuerza al texto a alinearse a la izquierda
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }
}

