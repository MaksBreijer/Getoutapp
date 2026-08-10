# Technische basis

Deze Next.js-site is voorbereid voor GitHub, Vercel en Supabase.

## Eenmalige koppeling

1. Maak een leeg GitHub-repository aan en push deze map naar de `main`-branch.
2. Importeer dat repository in Vercel.
3. Maak een Supabase-project aan.
4. Voeg in Vercel onder **Project Settings → Environment Variables** toe:
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`
5. Start daarna een nieuwe Vercel-deployment.

Kopieer voor lokaal ontwikkelen `.env.example` naar `.env.local` en vul daar
dezelfde publieke gegevens in. Zet nooit een Supabase service-role key in een
variabele die met `NEXT_PUBLIC_` begint.

## Controle

De route `/api/health` laat zien of de website lokaal of op Vercel draait en of
de publieke Supabase-instellingen aanwezig zijn. Er worden geen geheime waarden
teruggestuurd.
