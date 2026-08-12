import type { Metadata } from "next";

import { SITE_NAME } from "@/lib/site";
import { ContactPageContent } from "../../contact/contact-page";

const title = "Contact opnemen";
const description = "Neem contact op met GetOut voor vragen over de wekker-app, de GetOut-tag of je inschrijving voor de eerste oplage.";

export const metadata: Metadata = {
  title,
  description,
  alternates: { canonical: "/nl/contact", languages: { en: "/contact", nl: "/nl/contact" } },
  openGraph: { title: `${title} | GetOut`, description, url: "/nl/contact", siteName: SITE_NAME, locale: "nl_NL", type: "website", images: [{ url: "/og-nl.png", width: 1200, height: 630, alt: "GetOut-wekker voor iPhone" }] },
  twitter: { card: "summary_large_image", title: `${title} | GetOut`, description, images: ["/og-nl.png"] },
};

export default function DutchContactPage() {
  return <ContactPageContent locale="nl" />;
}
