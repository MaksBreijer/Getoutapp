# GetOut: wijzigingen en herstelpunten

Hier vind je de herkenbare versies van de website. Een herstelpunt blijft staan,
ook wanneer later nieuwe code wordt toegevoegd.

## Vaste herstelpunten

| Herstelpunt | Wat stond er op dat moment live? | Code bekijken |
| --- | --- | --- |
| `restore-2026-08-12-app-preview` | Website met interactieve preview van de app | [Bekijk versie](https://github.com/MaksBreijer/Getoutapp/tree/restore-2026-08-12-app-preview) |
| `restore-2026-08-12-language-switcher` | Engelse website met Nederlandse taalwisselaar | [Bekijk versie](https://github.com/MaksBreijer/Getoutapp/tree/restore-2026-08-12-language-switcher) |
| `restore-2026-08-12-simple-tag-copy` | Eenvoudige uitleg van de GetOut-tag | [Bekijk versie](https://github.com/MaksBreijer/Getoutapp/tree/restore-2026-08-12-simple-tag-copy) |
| `restore-2026-08-12-interactive-site` | Interactievere website | [Bekijk versie](https://github.com/MaksBreijer/Getoutapp/tree/restore-2026-08-12-interactive-site) |
| `restore-2026-08-12-dutch-seo` | Nederlandse teksten en SEO-verbeteringen | [Bekijk versie](https://github.com/MaksBreijer/Getoutapp/tree/restore-2026-08-12-dutch-seo) |
| `restore-2026-08-12-admin-login` | Eenvoudige login voor het dashboard | [Bekijk versie](https://github.com/MaksBreijer/Getoutapp/tree/restore-2026-08-12-admin-login) |

[Bekijk alle herstelpunten op GitHub](https://github.com/MaksBreijer/Getoutapp/tags)

## Een nieuwe wijziging terugdraaien

1. Open [Pull requests](https://github.com/MaksBreijer/Getoutapp/pulls?q=is%3Apr+is%3Aclosed).
2. Open de wijziging die je wilt terugdraaien.
3. Klik onderaan op **Revert**.
4. Bevestig de nieuwe pull request en voeg die samen.

GitHub maakt dan een nieuwe herstelcommit. De oude code en geschiedenis blijven
zichtbaar, zodat je niets definitief kwijtraakt.

## Terug naar een vast herstelpunt

Geef de naam van het herstelpunt aan Codex, bijvoorbeeld:

> Zet de website terug naar `restore-2026-08-12-app-preview`.

Codex maakt daarvan een nieuwe herstelcommit en pull request. Dat is veiliger dan
de geschiedenis van `main` te wissen.

## Werkwijze vanaf nu

Iedere losse wijziging krijgt:

1. een duidelijke branchnaam;
2. een eigen commit;
3. een pull request met uitleg;
4. een veilige merge naar `main`.

Zo blijft elke aanpassing zichtbaar en afzonderlijk terug te draaien.
