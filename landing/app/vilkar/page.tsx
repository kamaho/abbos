export default function Vilkar() {
  return (
    <main className="min-h-screen py-20 px-6">
      <div className="max-w-3xl mx-auto">
        <a href="/" className="text-blue-500 hover:text-blue-400 text-sm mb-8 inline-block">
          &larr; Tilbake til forsiden
        </a>

        <h1 className="text-4xl font-bold mb-8">Bruksvilkår</h1>
        <p className="text-gray-400 mb-8">Sist oppdatert: Februar 2026</p>

        <div className="prose prose-invert prose-gray max-w-none space-y-6 text-gray-300 leading-relaxed">
          <h2 className="text-2xl font-semibold text-white mt-8">1. Aksept av vilkår</h2>
          <p>
            Ved å bruke Abbos-appen eller besøke abbos.no godtar du disse bruksvilkårene. Hvis du
            ikke godtar vilkårene, ber vi deg om å ikke bruke tjenesten.
          </p>

          <h2 className="text-2xl font-semibold text-white mt-8">2. Tjenestebeskrivelse</h2>
          <p>
            Abbos er en app for å holde oversikt over personlige abonnementer. Appen lar deg
            registrere, organisere og følge med på abonnementer, samt motta varsler om kommende
            betalinger.
          </p>

          <h2 className="text-2xl font-semibold text-white mt-8">3. Brukerkonto</h2>
          <ul className="list-disc pl-6 space-y-2">
            <li>Du er ansvarlig for å holde kontoinformasjonen din oppdatert</li>
            <li>Du er ansvarlig for all aktivitet under din konto</li>
            <li>Du må være minst 13 år for å bruke tjenesten</li>
          </ul>

          <h2 className="text-2xl font-semibold text-white mt-8">4. Premium-abonnement</h2>
          <ul className="list-disc pl-6 space-y-2">
            <li>Premium koster 49 NOK/mnd eller 349 NOK/år</li>
            <li>Betaling håndteres av Stripe</li>
            <li>Abonnementet fornyes automatisk</li>
            <li>Du kan kansellere når som helst via Stripe-portalen</li>
            <li>Ved kansellering beholder du Premium-tilgang ut inneværende periode</li>
            <li>Vi tilbyr ikke refusjon for delvis brukte perioder</li>
          </ul>

          <h2 className="text-2xl font-semibold text-white mt-8">5. Brukerinnhold</h2>
          <p>
            Du beholder eierskapet til alle data du legger inn i appen. Vi bruker kun dataene
            dine for å levere tjenesten som beskrevet i personvernerklæringen.
          </p>

          <h2 className="text-2xl font-semibold text-white mt-8">6. Ansvarsbegrensning</h2>
          <p>
            Abbos er et verktøy for oversikt og påminnelser. Vi er ikke ansvarlige for:
          </p>
          <ul className="list-disc pl-6 space-y-2">
            <li>Feil i beløp eller datoer du selv har lagt inn</li>
            <li>Missede betalinger eller konsekvenser av dette</li>
            <li>Midlertidig utilgjengelighet av tjenesten</li>
            <li>Tap av data ved force majeure</li>
          </ul>

          <h2 className="text-2xl font-semibold text-white mt-8">7. Endringer</h2>
          <p>
            Vi kan oppdatere disse vilkårene. Vesentlige endringer varsles via e-post eller i
            appen minst 30 dager før de trer i kraft.
          </p>

          <h2 className="text-2xl font-semibold text-white mt-8">8. Kontakt</h2>
          <p>
            Spørsmål om vilkårene? Kontakt oss på{" "}
            <a href="mailto:hei@abbos.no" className="text-blue-400">hei@abbos.no</a>.
          </p>

          <h2 className="text-2xl font-semibold text-white mt-8">9. Gjeldende lov</h2>
          <p>
            Disse vilkårene er underlagt norsk lov. Eventuelle tvister skal løses ved norske
            domstoler.
          </p>
        </div>
      </div>
    </main>
  );
}
