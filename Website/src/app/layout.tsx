import type { Metadata } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import { headers } from "next/headers";
import "./globals.css";

const geistSans = Geist({ variable: "--font-geist-sans", subsets: ["latin"] });
const geistMono = Geist_Mono({ variable: "--font-geist-mono", subsets: ["latin"] });

export async function generateMetadata(): Promise<Metadata> {
  const requestHeaders = await headers();
  const host = requestHeaders.get("x-forwarded-host") ?? requestHeaders.get("host") ?? "nosnoozeclub.com";
  const protocol = requestHeaders.get("x-forwarded-proto") ?? (host.startsWith("localhost") ? "http" : "https");
  const origin = `${protocol}://${host}`;

  return {
    metadataBase: new URL(origin),
    title: {
      default: "GetOut — De uitknop van je wekker hangt ergens anders",
      template: "%s | GetOut",
    },
    description: "De fysieke iPhone-wekker die je aan de andere kant van de kamer stopt.",
    applicationName: "GetOut",
    openGraph: {
      title: "GetOut — De uitknop van je wekker hangt ergens anders",
      description: "De fysieke iPhone-wekker die je aan de andere kant van de kamer stopt.",
      type: "website",
      images: [{ url: `${origin}/og.png`, width: 1536, height: 864, alt: "GetOut-wekkerapp en NFC-tag" }],
    },
    twitter: {
      card: "summary_large_image",
      title: "GetOut — De uitknop van je wekker hangt ergens anders",
      description: "De fysieke iPhone-wekker die je aan de andere kant van de kamer stopt.",
      images: [`${origin}/og.png`],
    },
  };
}

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="nl">
      <body className={`${geistSans.variable} ${geistMono.variable}`}>{children}</body>
    </html>
  );
}
