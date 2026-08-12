import type { MetadataRoute } from "next";

import { SITE_URL } from "@/lib/site";

export default function sitemap(): MetadataRoute.Sitemap {
  const lastModified = new Date("2026-08-12");
  return [
    {
      url: SITE_URL,
      lastModified,
      changeFrequency: "weekly",
      priority: 1,
      alternates: { languages: { en: SITE_URL, nl: `${SITE_URL}/nl` } },
      images: [
        `${SITE_URL}/getout-hero-mockup-v2.png`,
        `${SITE_URL}/getout-tag-mockup-v2.png`,
      ],
    },
    {
      url: `${SITE_URL}/nl`,
      lastModified,
      changeFrequency: "weekly",
      priority: 0.9,
      alternates: { languages: { en: SITE_URL, nl: `${SITE_URL}/nl` } },
      images: [
        `${SITE_URL}/getout-hero-mockup-v2.png`,
        `${SITE_URL}/getout-tag-mockup-v2.png`,
      ],
    },
    {
      url: `${SITE_URL}/contact`,
      lastModified,
      changeFrequency: "yearly",
      priority: 0.5,
      alternates: { languages: { en: `${SITE_URL}/contact`, nl: `${SITE_URL}/nl/contact` } },
    },
    {
      url: `${SITE_URL}/nl/contact`,
      lastModified,
      changeFrequency: "yearly",
      priority: 0.4,
      alternates: { languages: { en: `${SITE_URL}/contact`, nl: `${SITE_URL}/nl/contact` } },
    },
  ];
}
