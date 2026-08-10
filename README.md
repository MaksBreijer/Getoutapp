# GetOut

Deze repository bevat beide onderdelen van GetOut:

- `GetOutApp/` — de native iOS-app.
- `Website/` — de Next.js-website, voorbereid voor Supabase en Vercel.

## Website publiceren

Importeer deze repository in Vercel en stel **Root Directory** in op `Website`.
Voeg daarna de publieke Supabase-variabelen uit `Website/.env.example` toe aan
de Vercel-projectinstellingen. De iOS-app blijft hierdoor volledig gescheiden
van de website-deployment.

Meer informatie staat in `Website/SETUP.md`.
