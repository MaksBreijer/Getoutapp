import type { MetadataRoute } from "next";

import { SITE_URL } from "@/lib/site";

export default function sitemap(): MetadataRoute.Sitemap {
  return [
    {
      url: SITE_URL,
      lastModified: new Date("2026-08-12"),
      changeFrequency: "weekly",
      priority: 1,
      images: [
        `${SITE_URL}/getout-hero-mockup-v2.png`,
        `${SITE_URL}/getout-tag-mockup-v2.png`,
      ],
    },
    {
      url: `${SITE_URL}/contact`,
      lastModified: new Date("2026-08-12"),
      changeFrequency: "yearly",
      priority: 0.5,
    },
  ];
}

