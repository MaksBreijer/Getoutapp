import type { Metadata } from "next";

import { MarketingPage } from "./marketing-page";
import { SITE_DESCRIPTION, SITE_TITLE } from "@/lib/site";

export const metadata: Metadata = {
  title: { absolute: SITE_TITLE },
  description: SITE_DESCRIPTION,
  alternates: {
    canonical: "/",
    languages: { "en": "/", "nl": "/nl" },
  },
};

export default function Home() {
  return <MarketingPage locale="en" />;
}
