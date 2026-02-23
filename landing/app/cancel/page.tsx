export default function Cancel() {
  return (
    <main className="min-h-screen flex items-center justify-center px-6">
      <div className="max-w-md text-center">
        <div className="text-6xl mb-6">😔</div>
        <h1 className="text-3xl font-bold mb-4">Betaling avbrutt</h1>
        <p className="text-gray-400 mb-8">
          Det ser ut som du avbrøt betalingen. Ingen bekymring — du kan prøve igjen
          når som helst.
        </p>
        <div className="flex flex-col gap-3">
          <a
            href="/#priser"
            className="inline-block bg-blue-600 hover:bg-blue-500 text-white px-8 py-3 rounded-xl font-medium transition"
          >
            Se priser igjen
          </a>
          <a
            href="/"
            className="inline-block text-gray-500 hover:text-white text-sm transition"
          >
            Tilbake til forsiden
          </a>
        </div>
      </div>
    </main>
  );
}
