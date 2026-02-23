const MONTHLY_CHECKOUT_URL = "https://checkout.stripe.com/pay/YOUR_MONTHLY_LINK";
const YEARLY_CHECKOUT_URL = "https://checkout.stripe.com/pay/YOUR_YEARLY_LINK";

export default function Home() {
  return (
    <main className="min-h-screen">
      <nav className="fixed top-0 w-full z-50 bg-gray-950/80 backdrop-blur-md border-b border-gray-800">
        <div className="max-w-6xl mx-auto px-6 py-4 flex items-center justify-between">
          <span className="text-xl font-bold tracking-tight">Abbos</span>
          <div className="flex items-center gap-4">
            <a href="#priser" className="text-sm text-gray-400 hover:text-white transition">
              Priser
            </a>
            <a
              href={MONTHLY_CHECKOUT_URL}
              className="text-sm bg-blue-600 hover:bg-blue-500 text-white px-4 py-2 rounded-lg transition"
            >
              Kom i gang
            </a>
          </div>
        </div>
      </nav>

      {/* Hero */}
      <section className="pt-32 pb-20 px-6">
        <div className="max-w-4xl mx-auto text-center">
          <h1 className="text-5xl md:text-7xl font-bold tracking-tight leading-tight">
            Alle abonnementer.
            <br />
            <span className="text-blue-500">Ett sted.</span>
          </h1>
          <p className="mt-6 text-lg md:text-xl text-gray-400 max-w-2xl mx-auto">
            Abbos gir deg full oversikt over hva du betaler for streaming, trening,
            forsikring og alt annet — slik at du kan ta smarte valg og spare penger.
          </p>
          <div className="mt-10 flex flex-col sm:flex-row gap-4 justify-center">
            <a
              href={MONTHLY_CHECKOUT_URL}
              className="bg-blue-600 hover:bg-blue-500 text-white px-8 py-4 rounded-xl text-lg font-medium transition"
            >
              Prøv Abbos nå
            </a>
            <a
              href="#funksjoner"
              className="border border-gray-700 hover:border-gray-500 text-gray-300 px-8 py-4 rounded-xl text-lg font-medium transition"
            >
              Se funksjoner
            </a>
          </div>
        </div>
      </section>

      {/* Features */}
      <section id="funksjoner" className="py-20 px-6 bg-gray-900/50">
        <div className="max-w-6xl mx-auto">
          <h2 className="text-3xl md:text-4xl font-bold text-center mb-16">
            Alt du trenger for å ha kontroll
          </h2>
          <div className="grid md:grid-cols-3 gap-8">
            <FeatureCard
              icon="📊"
              title="Fullstendig oversikt"
              description="Se alle abonnementer samlet med månedlig og årlig totalkostnad. Visualiser forbruk per kategori."
            />
            <FeatureCard
              icon="🔔"
              title="Smarte varsler"
              description="Få beskjed før du blir trukket. Aldri bli overrasket av uventede betalinger igjen."
            />
            <FeatureCard
              icon="📅"
              title="Kalendervisning"
              description="Se nøyaktig når pengene trekkes med en visuell kalender. Planlegg økonomien din bedre."
            />
            <FeatureCard
              icon="🇳🇴"
              title="Laget for Norge"
              description="Ferdig oppsatt med norske tjenester som Netflix, Spotify, SATS, Viaplay, Telenor og 40+ flere."
            />
            <FeatureCard
              icon="☁️"
              title="Skysynkronisering"
              description="Data synkroniseres sikkert mellom enhetene dine. Fungerer også offline."
            />
            <FeatureCard
              icon="🔒"
              title="Personvern først"
              description="Dine data er dine. Vi selger aldri informasjonen din og har ingen tracking."
            />
          </div>
        </div>
      </section>

      {/* Pricing */}
      <section id="priser" className="py-20 px-6">
        <div className="max-w-4xl mx-auto">
          <h2 className="text-3xl md:text-4xl font-bold text-center mb-4">
            Enkle, rettferdige priser
          </h2>
          <p className="text-gray-400 text-center mb-16 max-w-xl mx-auto">
            Start gratis med opptil 5 abonnementer. Oppgrader til Premium for full tilgang.
          </p>
          <div className="grid md:grid-cols-2 gap-8 max-w-3xl mx-auto">
            <div className="border border-gray-800 rounded-2xl p-8">
              <h3 className="text-lg font-semibold text-gray-400">Gratis</h3>
              <div className="mt-4 mb-8">
                <span className="text-4xl font-bold">0 kr</span>
                <span className="text-gray-500">/mnd</span>
              </div>
              <ul className="space-y-3 text-sm text-gray-400">
                <li className="flex items-center gap-2">
                  <span className="text-green-500">✓</span> Opptil 5 abonnementer
                </li>
                <li className="flex items-center gap-2">
                  <span className="text-green-500">✓</span> Dashboard med KPI-er
                </li>
                <li className="flex items-center gap-2">
                  <span className="text-green-500">✓</span> Kalendervisning
                </li>
                <li className="flex items-center gap-2">
                  <span className="text-green-500">✓</span> Grunnleggende varsler
                </li>
              </ul>
            </div>

            <div className="border-2 border-blue-600 rounded-2xl p-8 relative">
              <span className="absolute -top-3 left-1/2 -translate-x-1/2 bg-blue-600 text-white text-xs font-bold px-3 py-1 rounded-full">
                ANBEFALT
              </span>
              <h3 className="text-lg font-semibold">Premium</h3>
              <div className="mt-4 mb-2">
                <span className="text-4xl font-bold">49 kr</span>
                <span className="text-gray-500">/mnd</span>
              </div>
              <p className="text-sm text-gray-500 mb-8">
                eller 349 kr/år (spar 239 kr)
              </p>
              <ul className="space-y-3 text-sm text-gray-300">
                <li className="flex items-center gap-2">
                  <span className="text-green-500">✓</span> Ubegrensede abonnementer
                </li>
                <li className="flex items-center gap-2">
                  <span className="text-green-500">✓</span> Detaljert kategorivisning
                </li>
                <li className="flex items-center gap-2">
                  <span className="text-green-500">✓</span> Betalingshistorikk
                </li>
                <li className="flex items-center gap-2">
                  <span className="text-green-500">✓</span> Egendefinerte varsler
                </li>
                <li className="flex items-center gap-2">
                  <span className="text-green-500">✓</span> Eksporter til CSV
                </li>
                <li className="flex items-center gap-2">
                  <span className="text-green-500">✓</span> Widgets
                </li>
                <li className="flex items-center gap-2">
                  <span className="text-green-500">✓</span> Prioritert support
                </li>
              </ul>
              <div className="mt-8 flex flex-col gap-3">
                <a
                  href={MONTHLY_CHECKOUT_URL}
                  className="block text-center bg-blue-600 hover:bg-blue-500 text-white py-3 rounded-xl font-medium transition"
                >
                  49 kr/mnd
                </a>
                <a
                  href={YEARLY_CHECKOUT_URL}
                  className="block text-center border border-blue-600 hover:bg-blue-600/10 text-blue-400 py-3 rounded-xl font-medium transition"
                >
                  349 kr/år — spar 40%
                </a>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Footer */}
      <footer className="border-t border-gray-800 py-12 px-6">
        <div className="max-w-6xl mx-auto flex flex-col md:flex-row items-center justify-between gap-6">
          <div className="text-sm text-gray-500">
            &copy; {new Date().getFullYear()} Abbos. Alle rettigheter reservert.
          </div>
          <div className="flex gap-6 text-sm text-gray-500">
            <a href="/personvern" className="hover:text-white transition">
              Personvern
            </a>
            <a href="/vilkar" className="hover:text-white transition">
              Vilkår
            </a>
            <a href="mailto:hei@abbos.no" className="hover:text-white transition">
              Kontakt
            </a>
          </div>
        </div>
      </footer>
    </main>
  );
}

function FeatureCard({
  icon,
  title,
  description,
}: {
  icon: string;
  title: string;
  description: string;
}) {
  return (
    <div className="bg-gray-900 border border-gray-800 rounded-2xl p-6 hover:border-gray-700 transition">
      <div className="text-3xl mb-4">{icon}</div>
      <h3 className="text-lg font-semibold mb-2">{title}</h3>
      <p className="text-sm text-gray-400 leading-relaxed">{description}</p>
    </div>
  );
}
