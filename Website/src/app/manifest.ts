import type { MetadataRoute } from "next";

import { SITE_DESCRIPTION, SITE_NAME } from "@/lib/site";

export default function manifest(): MetadataRoute.Manifest {
  return {
    name: `${SITE_NAME} — NFC-wekker voor iPhone`,
    short_name: SITE_NAME,
    description: SITE_DESCRIPTION,
    start_url: "/",
    display: "standalone",
    background_color: "#f4f0e6",
    theme_color: "#f87836",
    lang: "nl-NL",
    icons: [
      {
        src: "/icon.png",
        sizes: "415x415",
        type: "image/png",
      },
    ],
  };
}

