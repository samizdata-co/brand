# CV

Nicu Calcea's CV in English and Romanian, typeset with [Typst](https://typst.app/) in the SAMIZDATA identity.

```sh
./build.sh
```

Output: `output/Nicu-Calcea-CV.pdf` and `output/Nicu-Calcea-CV-RO.pdf`. The script uses `typst` if it's installed (`pacman -S typst`), otherwise the copy bundled with Quarto (`quarto typst`).

## Where things live

- **Facts** come from [`../data/cv.json`](../data/cv.json): roles, dates, positions, summaries, locations, education, certificates and languages. Fix them there, so the websites get the fix too.
- **Colours** are read from [`../_brand.yml`](../_brand.yml) at build time.
- **[`cv.yml`](cv.yml)** decides what the CV shows: which roles, in what order, the links and italics inside summaries, the bylines, projects and skills lists, and the contact block. It also holds all the Romanian text: labels, the tagline, and a `ro` block per role and degree.
- **[`cv.typ`](cv.typ)** is the layout.
- **`fonts/`** has local Space Grotesk and Work Sans (OFL), so the build doesn't depend on system fonts.
- **`icons/`** has the favicons beside each role and degree, from the same Google favicon service nicu.md uses. They're saved in the repo so the build works offline. Run `./fetch-icons.py` after adding an entry with a new domain. Sites Google has no icon for get the briefcase, as on nicu.md. To use your own icon, save it as `icons/<domain>.png` or `.svg` and run the script again.

## Keeping the two languages in step

Summaries in cv.json are English. When you change one, update its `ro` block in cv.yml. Links are matched by phrase. If a linked phrase disappears from a summary, the build stops and names the phrase, so a link can't drop out unnoticed. A link target that isn't a URL is a publisher from cv.json's publications, and it points to that publisher's bylines on nicu.md.
