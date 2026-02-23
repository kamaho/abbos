export default function Personvern() {
  return (
    <main className="min-h-screen py-20 px-6">
      <div className="max-w-3xl mx-auto">
        <a href="/" className="text-blue-500 hover:text-blue-400 text-sm mb-8 inline-block">
          &larr; Tilbake til forsiden
        </a>

        <h1 className="text-4xl font-bold mb-8">Personvernerklæring</h1>
        <p className="text-gray-400 mb-8">Sist oppdatert: Februar 2026</p>

        <div className="prose prose-invert prose-gray max-w-none space-y-6 text-gray-300 leading-relaxed">
          <h2 className="text-2xl font-semibold text-white mt-8">1. Hvem er vi?</h2>
          <p>
            Abbos (&quot;vi&quot;, &quot;oss&quot;, &quot;vår&quot;) er en norsk app som hjelper brukere med å holde
            oversikt over sine abonnementer. Kontakt oss på{" "}
            <a href="mailto:hei@abbos.no" className="text-blue-400">hei@abbos.no</a>.
          </p>

          <h2 className="text-2xl font-semibold text-white mt-8">2. Hvilke data samler vi inn?</h2>
          <p>Vi samler kun inn data som er nødvendig for å levere tjenesten:</p>
          <ul className="list-disc pl-6 space-y-2">
            <li><strong>Kontoinformasjon:</strong> E-postadresse og navn (via Apple Sign In eller registrering)</li>
            <li><strong>Abonnementsdata:</strong> Informasjon om abonnementer du legger til (navn, pris, frekvens, datoer)</li>
            <li><strong>Betalingsinformasjon:</strong> Håndteres utelukkende av Stripe. Vi lagrer aldri kortnummer eller bankdetaljer.</li>
            <li><strong>Tekniske data:</strong> Device token for push-varsler</li>
          </ul>

          <h2 className="text-2xl font-semibold text-white mt-8">3. Hvordan bruker vi dataene?</h2>
          <ul className="list-disc pl-6 space-y-2">
            <li>For å gi deg oversikt over dine abonnementer</li>
            <li>For å sende varsler om kommende betalinger</li>
            <li>For å synkronisere data mellom enheter</li>
            <li>For å håndtere betalinger for Premium-abonnementet</li>
          </ul>

          <h2 className="text-2xl font-semibold text-white mt-8">4. Deling av data</h2>
          <p>
            Vi selger aldri dine data. Vi deler kun data med:
          </p>
          <ul className="list-disc pl-6 space-y-2">
            <li><strong>Supabase:</strong> Vår databaseleverandør (EU-basert)</li>
            <li><strong>Stripe:</strong> For betalingshåndtering</li>
            <li><strong>Apple:</strong> For push-varsler og Apple Sign In</li>
          </ul>

          <h2 className="text-2xl font-semibold text-white mt-8">5. Dine rettigheter</h2>
          <p>I henhold til GDPR har du rett til å:</p>
          <ul className="list-disc pl-6 space-y-2">
            <li>Få innsyn i dine data</li>
            <li>Rette uriktige data</li>
            <li>Slette alle dine data</li>
            <li>Eksportere dine data (CSV-eksport i appen)</li>
            <li>Trekke tilbake samtykke</li>
          </ul>

          <h2 className="text-2xl font-semibold text-white mt-8">6. Sikkerhet</h2>
          <p>
            Alle data overføres kryptert (TLS/HTTPS). Databasen er beskyttet med Row Level
            Security — du kan kun se dine egne data. Passord hastes med bcrypt.
          </p>

          <h2 className="text-2xl font-semibold text-white mt-8">7. Kontakt</h2>
          <p>
            Spørsmål om personvern? Kontakt oss på{" "}
            <a href="mailto:hei@abbos.no" className="text-blue-400">hei@abbos.no</a>.
          </p>
        </div>
      </div>
    </main>
  );
}
