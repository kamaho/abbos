export default function Success() {
  return (
    <main className="min-h-screen flex items-center justify-center px-6">
      <div className="max-w-md text-center">
        <div className="text-6xl mb-6">🎉</div>
        <h1 className="text-3xl font-bold mb-4">Takk for at du ble Premium!</h1>
        <p className="text-gray-400 mb-8">
          Betalingen din er bekreftet. Åpne Abbos-appen for å få tilgang til alle
          Premium-funksjoner.
        </p>
        <a
          href="/"
          className="inline-block bg-blue-600 hover:bg-blue-500 text-white px-8 py-3 rounded-xl font-medium transition"
        >
          Tilbake til forsiden
        </a>
      </div>
    </main>
  );
}
