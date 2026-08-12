import type { Metadata } from "next";

import { MarketingPage } from "../marketing-page";
import { SITE_DESCRIPTION_NL, SITE_TITLE_NL } from "@/lib/site";

export const metadata: Metadata = {
  title: { absolute: SITE_TITLE_NL },
  description: SITE_DESCRIPTION_NL,
  alternates: {
    canonical: "/nl",
    languages: { "en": "/", "nl": "/nl" },
  },
  openGraph: {
    title: SITE_TITLE_NL,
    description: SITE_DESCRIPTION_NL,
    url: "/nl",
    locale: "nl_NL",
    images: [{ url: "/og-nl.png", width: 1200, height: 630, alt: "GetOut: de uitknop van je wekker hangt ergens anders" }],
  },
  twitter: {
    card: "summary_large_image",
    title: SITE_TITLE_NL,
    description: SITE_DESCRIPTION_NL,
    images: ["/og-nl.png"],
  },
};

export default function DutchHome() {
  return <MarketingPage locale="nl" />;
}
