// Define la clase 'Recipe' que representa el modelo de datos de una receta
class Recipe {
  // Propiedades finales (no pueden cambiar después de la creación)
  final String id; // ID único de la receta (ej: "52772")
  final String name; // Nombre (ej: "Spaghetti Carbonara")
  final String imageUrl; // URL de la imagen

  // Propiedades opcionales (pueden ser nulas)
  final String? category; // Categoría (ej: "Pasta")
  final String? area; // Región (ej: "Italian")
  final String? instructions; // Instrucciones de preparación

  // Mapa para ingredientes y sus medidas
  final Map<String, String> ingredients;

  // Propiedad variable (puede cambiar) para saber si es favorita
  bool isFavorite;

  // Constructor de la clase
  Recipe({
    required this.id, // 'id' es requerido
    required this.name, // 'name' es requerido
    required this.imageUrl, // 'imageUrl' es requerida
    this.category, // Opcional
    this.area, // Opcional
    this.instructions, // Opcional
    this.ingredients = const {}, // Opcional, con valor por defecto (mapa vacío)
    this.isFavorite = false, // Opcional, con valor por defecto (falso)
  });

  // 'factory constructor' para crear una instancia de Recipe desde un JSON (mapa)
  // Usado para las listas de recetas (búsqueda, categorías)
  factory Recipe.fromJsonList(Map<String, dynamic> json) {
    // Retorna una nueva instancia de Recipe mapeando los campos del JSON
    return Recipe(
      id: json['idMeal'], // Mapea 'idMeal' del JSON a 'id'
      name: json['strMeal'], // Mapea 'strMeal' del JSON a 'name'
      imageUrl: json['strMealThumb'], // Mapea 'strMealThumb' del JSON a 'imageUrl'
    );
  }

  // 'factory constructor' para crear una instancia de Recipe desde el JSON de detalle
  factory Recipe.fromDetailJson(Map<String, dynamic> json) {
    // Mapa temporal para almacenar ingredientes
    Map<String, String> ingredientsMap = {};

    // La API de TheMealDB tiene hasta 20 ingredientes (strIngredient1, strIngredient2...)
    // Este bucle 'for' itera del 1 al 20
    for (int i = 1; i <= 20; i++) {
      // Obtiene el nombre del ingrediente (ej: json['strIngredient1'])
      final ingredient = json['strIngredient$i'];
      // Obtiene la medida del ingrediente (ej: json['strMeasure1'])
      final measure = json['strMeasure$i'];

      // Verifica que el ingrediente y la medida no sean nulos ni estén vacíos
      if (ingredient != null &&
          ingredient.isNotEmpty &&
          measure != null &&
          measure.isNotEmpty) {
        // Añade el ingrediente y su medida al mapa
        ingredientsMap[ingredient] = measure;
      }
    }

    // Retorna una nueva instancia de Recipe con todos los datos del detalle
    return Recipe(
      id: json['idMeal'],
      name: json['strMeal'],
      imageUrl: json['strMealThumb'],
      category: json['strCategory'], // Categoría
      area: json['strArea'], // Área o región
      instructions: json['strInstructions'], // Instrucciones
      ingredients: ingredientsMap, // El mapa de ingredientes que creamos
    );
  }
}
