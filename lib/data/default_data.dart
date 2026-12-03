import '../models/question.dart';
import '../models/quiz.dart';

/// Categorías fijas de la app.
const categories = <Map<String, String>>[
  {'id': 'lugares', 'name': 'Lugares'},
  {'id': 'animales', 'name': 'Animales'},
  {'id': 'objetos', 'name': 'Objetos'},
  {'id': 'deportes', 'name': 'Deportes'},
  {'id': 'naturaleza', 'name': 'Naturaleza'},
  {'id': 'frutas', 'name': 'Frutas'},
];

/// Cuestionarios de ejemplo (solo lectura). Se muestran junto a los que los
/// usuarios crean en Firestore.
final List<Quiz> defaultQuizzes = [
  Quiz(
    id: 'demo-lugares',
    title: 'Viaje por el mundo',
    categoryId: 'lugares',
    questions: const [
      Question(
        text: '¿Cuál es la capital de Francia?',
        options: ['Roma', 'París', 'Madrid', 'Lisboa'],
        correctOptionIndex: 1,
      ),
      Question(
        text: '¿En qué país están las pirámides de Guiza?',
        options: ['Egipto', 'Grecia', 'India', 'Perú'],
        correctOptionIndex: 0,
      ),
      Question(
        text: '¿Qué océano está entre América y Europa?',
        options: ['Índico', 'Ártico', 'Atlántico', 'Pacífico'],
        correctOptionIndex: 2,
      ),
      Question(
        text: '¿En qué país se encuentra Machu Picchu?',
        options: ['México', 'Perú', 'Chile', 'Bolivia'],
        correctOptionIndex: 1,
      ),
      Question(
        text: '¿En qué país está el Taj Mahal?',
        options: ['Pakistán', 'India', 'Nepal', 'Tailandia'],
        correctOptionIndex: 1,
      ),
    ],
  ),
  Quiz(
    id: 'demo-animales',
    title: 'Mundo animal',
    categoryId: 'animales',
    questions: const [
      Question(
        text: '¿Cuál es el mamífero más grande?',
        options: ['Elefante africano', 'Ballena azul', 'Jirafa', 'Hipopótamo'],
        correctOptionIndex: 1,
      ),
      Question(
        text: '¿Cuántas patas tiene una araña?',
        options: ['6', '8', '10', '12'],
        correctOptionIndex: 1,
      ),
      Question(
        text: '¿Qué animal es conocido como el mejor amigo del ser humano?',
        options: ['Gato', 'Caballo', 'Perro', 'Conejo'],
        correctOptionIndex: 2,
      ),
      Question(
        text: '¿Cuál de estos animales pone huevos?',
        options: ['Vaca', 'Gallina', 'Perro', 'Caballo'],
        correctOptionIndex: 1,
      ),
      Question(
        text: '¿Cuál es el animal terrestre más rápido?',
        options: ['León', 'Guepardo', 'Caballo', 'Antílope'],
        correctOptionIndex: 1,
      ),
    ],
  ),
  Quiz(
    id: 'demo-objetos',
    title: 'Objetos cotidianos',
    categoryId: 'objetos',
    questions: const [
      Question(
        text: '¿Qué instrumento sirve para medir la temperatura?',
        options: ['Brújula', 'Termómetro', 'Regla', 'Reloj'],
        correctOptionIndex: 1,
      ),
      Question(
        text: '¿Con qué objeto escribimos en una pizarra?',
        options: ['Tiza', 'Tenedor', 'Pincel', 'Llave'],
        correctOptionIndex: 0,
      ),
      Question(
        text: '¿Qué usamos para ver objetos muy pequeños?',
        options: ['Telescopio', 'Microscopio', 'Periscopio', 'Binoculares'],
        correctOptionIndex: 1,
      ),
      Question(
        text: '¿Qué objeto usamos para saber la hora?',
        options: ['Brújula', 'Reloj', 'Balanza', 'Regla'],
        correctOptionIndex: 1,
      ),
      Question(
        text: '¿Qué usamos para cortar papel?',
        options: ['Tijeras', 'Cuchara', 'Martillo', 'Peine'],
        correctOptionIndex: 0,
      ),
    ],
  ),
  Quiz(
    id: 'demo-deportes',
    title: 'Deportes para todos',
    categoryId: 'deportes',
    questions: const [
      Question(
        text: '¿Cuántos jugadores por equipo hay en la cancha de fútbol?',
        options: ['9', '10', '11', '12'],
        correctOptionIndex: 2,
      ),
      Question(
        text: '¿En qué deporte se usa una raqueta y un volante?',
        options: ['Bádminton', 'Béisbol', 'Rugby', 'Natación'],
        correctOptionIndex: 0,
      ),
      Question(
        text: '¿Cada cuántos años se celebran normalmente los Juegos Olímpicos de verano?',
        options: ['2', '3', '4', '5'],
        correctOptionIndex: 2,
      ),
      Question(
        text: '¿En qué deporte se encesta un balón en un aro?',
        options: ['Voleibol', 'Baloncesto', 'Tenis', 'Natación'],
        correctOptionIndex: 1,
      ),
      Question(
        text: '¿Qué deporte se juega en el torneo de Wimbledon?',
        options: ['Golf', 'Tenis', 'Críquet', 'Rugby'],
        correctOptionIndex: 1,
      ),
    ],
  ),
  Quiz(
    id: 'demo-naturaleza',
    title: 'Planeta Tierra',
    categoryId: 'naturaleza',
    questions: const [
      Question(
        text: '¿Qué gas absorben principalmente las plantas?',
        options: ['Oxígeno', 'Dióxido de carbono', 'Helio', 'Hidrógeno'],
        correctOptionIndex: 1,
      ),
      Question(
        text: '¿Cuál es el planeta más cercano al Sol?',
        options: ['Venus', 'Tierra', 'Marte', 'Mercurio'],
        correctOptionIndex: 3,
      ),
      Question(
        text: '¿Cómo se llama el proceso por el que el agua cae de las nubes?',
        options: ['Evaporación', 'Condensación', 'Precipitación', 'Filtración'],
        correctOptionIndex: 2,
      ),
      Question(
        text: '¿Cuántos planetas tiene el sistema solar?',
        options: ['7', '8', '9', '10'],
        correctOptionIndex: 1,
      ),
      Question(
        text: '¿Qué planeta es conocido como el planeta rojo?',
        options: ['Venus', 'Marte', 'Júpiter', 'Saturno'],
        correctOptionIndex: 1,
      ),
    ],
  ),
  Quiz(
    id: 'demo-frutas',
    title: 'Frutas y sabores',
    categoryId: 'frutas',
    questions: const [
      Question(
        text: '¿Qué fruta suele ser amarilla y curva?',
        options: ['Plátano', 'Fresa', 'Uva', 'Ciruela'],
        correctOptionIndex: 0,
      ),
      Question(
        text: '¿Cuál de estas frutas tiene semillas pequeñas por fuera?',
        options: ['Manzana', 'Fresa', 'Pera', 'Naranja'],
        correctOptionIndex: 1,
      ),
      Question(
        text: '¿De qué fruta se obtiene normalmente el guacamole?',
        options: ['Aguacate', 'Mango', 'Limón', 'Papaya'],
        correctOptionIndex: 0,
      ),
      Question(
        text: '¿De qué fruta se hace normalmente el vino?',
        options: ['Uva', 'Pera', 'Mango', 'Melón'],
        correctOptionIndex: 0,
      ),
      Question(
        text: '¿Qué fruta tropical tiene una corona de hojas en la parte superior?',
        options: ['Piña', 'Sandía', 'Mango', 'Papaya'],
        correctOptionIndex: 0,
      ),
    ],
  ),
];
