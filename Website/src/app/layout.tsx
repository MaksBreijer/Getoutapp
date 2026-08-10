import type { Metadata } from "next";
import { Instrument_Sans, Instrument_Serif } from "next/font/google";
import { headers } from "next/headers";
import "./globals.css";

const instrumentSans = Instrument_Sans({
  variable: "--font-instrument-sans",
  subsets: ["latin"],
  display: "swap",
});

const instrumentSerif = Instrument_Serif({
  variable: "--font-instrument-serif",
  subsets: ["latin"],
  weight: "400",
  style: ["normal", "italic"],
  display: "swap",
});

export async function generateMetadata(): Promise<Metadata> {
  const requestHeaders = await headers();
  const host = requestHeaders.get("x-forwarded-host") ?? requestHeaders.get("host") ?? "nosnoozeclub.com";
  const protocol = requestHeaders.get("x-forwarded-proto") ?? (host.startsWith("localhost") ? "http" : "https");
  const origin = `${protocol}://${host}`;

  return {
    metadataBase: new URL(origin),
    title: {
      default: "GetOut — Your morning starts across the room",
      template: "%s | GetOut",
    },
    description: "The physical iPhone alarm you finish across the room.",
    applicationName: "GetOut",
    icons: { icon: "/favicon.svg" },
    openGraph: {
      title: "GetOut — Your morning starts across the room",
      description: "The physical iPhone alarm you finish across the room.",
      type: "website",
      images: [{ url: `${origin}/og.png`, width: 1536, height: 864, alt: "GetOut alarm app and NFC tag" }],
    },
    twitter: {
      card: "summary_large_image",
      title: "GetOut — Your morning starts across the room",
      description: "The physical iPhone alarm you finish across the room.",
      images: [`${origin}/og.png`],
    },
  };
}

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body className={`${instrumentSans.variable} ${instrumentSerif.variable}`}>{children}</body>
    </html>
  );
}
