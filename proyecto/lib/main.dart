// Importa los widgets de Material Design
import 'package:flutter/material.dart';
// Importa el 'provider' para manejar el estado
import 'package:provider/provider.dart';
// Importa el servicio que maneja la lógica de la app
import 'services/recipe_service.dart';
// Importa las pantallas de la app
import 'screens/home_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/search_screen.dart';
import 'screens/detail_screen.dart';

// Punto de entrada principal de la aplicación
void main() {
  runApp(
    // Envolvemos la app con ChangeNotifierProvider
    // 'create' crea una instancia de RecipeService
    ChangeNotifierProvider(
      create: (context) => RecipeService(),
      // 'child' es la aplicación en sí
      child: const MyApp(),
    ),
  );
}

// Widget principal de la aplicación
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Usamos un 'Consumer' para "escuchar" los cambios en RecipeService
    // Específicamente, para saber si 'isDarkMode' cambió
    return Consumer<RecipeService>(
      builder: (context, recipeService, child) {
        // MaterialApp es la raíz de la aplicación
        return MaterialApp(
          title: 'RecipeNow', // Título de la app

          // --- ¡CAMBIOS PARA MODO OSCURO! ---
          // 1. Define el tema claro (el que ya teníamos)
          theme: ThemeData(
            brightness: Brightness.light, // Indica que es un tema claro
            primarySwatch: Colors.orange, // Color principal
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              elevation: 0,
              iconTheme: IconThemeData(color: Colors.black),
              titleTextStyle: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            scaffoldBackgroundColor: Colors.white, // Fondo de la app
            fontFamily: 'Roboto', // Tipografía
            colorScheme: ColorScheme.fromSwatch(
              primarySwatch: Colors.orange,
              brightness: Brightness.light, // Importante
            ).copyWith(
              secondary: const Color(0xFFE6E0F8), // Lila del perfil
            ),
          ),

          // 2. Define el tema oscuro
          darkTheme: ThemeData(
            brightness: Brightness.dark, // Indica que es un tema oscuro
            primarySwatch: Colors.orange, // Mantenemos el naranja como acento
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.grey[900], // Fondo de AppBar oscuro
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.white), // Íconos blancos
              titleTextStyle: const TextStyle(
                color: Colors.white, // Texto de AppBar blanco
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            scaffoldBackgroundColor: const Color(0xFF121212), // Fondo de app oscuro
            fontFamily: 'Roboto',
            colorScheme: ColorScheme.fromSwatch(
              primarySwatch: Colors.orange,
              brightness: Brightness.dark, // Importante
            ).copyWith(
              secondary: const Color(0xFFE6E0F8), // Lila (se mantiene)
            ),
          ),

          // 3. Le dice a MaterialApp qué tema usar
          // 'recipeService.isDarkMode' viene del provider
          themeMode: recipeService.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          // --- FIN DE CAMBIOS MODO OSCURO ---

          debugShowCheckedModeBanner: false, // Quita la cinta de "DEBUG"
          
          // Rutas de navegación estáticas
          initialRoute: '/', // Ruta inicial
          routes: {
            '/': (context) => const MainNavigator(), // La página con la barra inferior
            '/search': (context) => const SearchScreen(), // La página de búsqueda
          },
          
          // Rutas de navegación dinámicas (para /detail/ID_DE_RECETA)
          onGenerateRoute: (settings) {
            // Verifica si la ruta empieza con '/detail/'
            if (settings.name != null && settings.name!.startsWith('/detail/')) {
              // Obtiene el ID que viene después de '/detail/'
              final recipeId = settings.name!.split('/').last;
              // Crea la ruta a la pantalla de detalle y le pasa el ID
              return MaterialPageRoute(
                builder: (context) => DetailScreen(recipeId: recipeId),
              );
            }
            return null; // Si no es una ruta de detalle, no hace nada
          },
        );
      },
    );
  }
}

// Widget que maneja la barra de navegación inferior
class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  // Variable para saber qué ícono de la barra está seleccionado
  int _selectedIndex = 0;

  // Lista de las 3 pantallas principales
  final List<Widget> _screens = [
    const HomeScreen(), // Índice 0
    const FavoritesScreen(), // Índice 1
    const ProfileScreen(), // Índice 2
  ];

  // Función que se llama cuando se toca un ícono de la barra
  void _onItemTapped(int index) {
    // Actualiza el estado con el nuevo índice
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack es un widget que muestra solo uno de sus hijos a la vez
      // Muestra el widget en la posición '_selectedIndex' de la lista '_screens'
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      // La barra de navegación inferior
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex, // Marca el ícono actual como seleccionado
        onTap: _onItemTapped, // Llama a esta función cuando se toca un ícono
        selectedItemColor: Colors.orange, // Color del ícono seleccionado
        unselectedItemColor: Colors.grey, // Color de los íconos no seleccionados
        showUnselectedLabels: true, // Muestra el texto de los no seleccionados
        // Lista de los 3 botones de la barra
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined), // Ícono normal
            activeIcon: Icon(Icons.home), // Ícono cuando está seleccionado
            label: 'Inicio', // Texto
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

