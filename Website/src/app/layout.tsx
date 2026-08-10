import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Websitebasis",
  description: "Next.js-website voorbereid voor Supabase en Vercel.",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="nl" className="h-full antialiased">
      <body className="min-h-full flex flex-col">{children}</body>
    </html>
  );
}
