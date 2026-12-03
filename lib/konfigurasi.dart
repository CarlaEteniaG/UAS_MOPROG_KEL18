// Pertahankan Web OAuth client ID milik repository. Bukan password atau secret.
// Android OAuth client dan SHA-1 laptop tetap perlu didaftarkan di Google Cloud.
const googleWebClientId = String.fromEnvironment(
  'GOOGLE_WEB_CLIENT_ID',
  defaultValue: '746438939765-snufqr0pgvb74q6vigbg7eu2ep0nqbkr.apps.googleusercontent.com',
);
// PIN kasir lokal. Bisa diganti saat build dengan --dart-define=KASIR_PIN=...
const cashierPin = String.fromEnvironment('KASIR_PIN', defaultValue: '246810');
