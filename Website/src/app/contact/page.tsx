import type { Metadata } from "next";

import { SITE_NAME } from "@/lib/site";

import { ContactPageContent } from "./contact-page";

const title = "Contact GetOut";
const description = "Contact GetOut with questions about the alarm app, the GetOut tag or your first-drop sign-up.";

export const metadata: Metadata = {
  title,
  description,
  alternates: { canonical: "/contact", languages: { en: "/contact", nl: "/nl/contact" } },
  openGraph: { title: `${title} | GetOut`, description, url: "/contact", siteName: SITE_NAME, locale: "en_US", type: "website", images: [{ url: "/og.png", width: 1200, height: 630, alt: "GetOut alarm for iPhone" }] },
  twitter: { card: "summary_large_image", title: `${title} | GetOut`, description, images: ["/og.png"] },
};

export default function ContactPage() {
  return <ContactPageContent locale="en" />;
}
