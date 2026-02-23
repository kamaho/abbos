import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Abbos – Hold oversikt over abonnementene dine",
  description:
    "Abbos hjelper deg å holde oversikt over alle dine abonnementer. Se hva du bruker, få varsler før trekk, og ta kontroll over økonomien.",
  openGraph: {
    title: "Abbos – Din abonnementsoversikt",
    description: "Hold oversikt over alle abonnementer. Se forbruk, få varsler, spar penger.",
    url: "https://abbos.no",
    siteName: "Abbos",
    locale: "nb_NO",
    type: "website",
  },
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="nb" className="dark">
      <body className="bg-gray-950 text-gray-100 antialiased">{children}</body>
    </html>
  );
}
