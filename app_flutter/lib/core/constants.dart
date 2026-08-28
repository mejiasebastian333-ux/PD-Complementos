const List<String> zonas = ['Norte', 'Sur', 'Centro', 'Occidente', 'Chapinero'];
const List<String> estados = [
  'pendiente',
  'en_camino',
  'entregado',
  'cancelado',
];
const List<String> metodosPago = ['efectivo', 'tarjeta', 'app'];

// Corriendo en Chrome, el backend en Docker es visible directo en localhost.
// Si mas adelante se prueba en un emulador Android, esto debe cambiar a
// 'http://10.0.2.2:3000' (asi resuelve "localhost del host" el emulador).
const String apiBaseUrl = 'http://localhost:3000';
