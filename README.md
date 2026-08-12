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

## Wijzigingen bekijken of terugdraaien

- [Bekijk alle commits](https://github.com/MaksBreijer/Getoutapp/commits/main/)
- [Bekijk pull requests](https://github.com/MaksBreijer/Getoutapp/pulls?q=is%3Apr)
- [Bekijk vaste herstelpunten](https://github.com/MaksBreijer/Getoutapp/tags)
- [Lees het eenvoudige hersteloverzicht](HERSTELPUNTEN.md)

Nieuwe wijzigingen krijgen ieder een eigen commit en pull request. Daardoor is
duidelijk wat er is aangepast en kan een samengevoegde wijziging via **Revert**
veilig worden teruggedraaid.
