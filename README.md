# [zaremba.dev](https://zaremba.dev)

A static single-page site showcasing the third-party Mac applications I use daily. Built as a single `index.html` with zero dependencies and no build step. App icons in `icons/` are pulled from the installed apps with `swift scripts/app-icons.swift`.

## Hosting

Deployed on [Cloudflare Pages](https://pages.cloudflare.com) as a Direct Upload project, so pushing doesn't deploy. Deploy with wrangler:

```sh
d=$(mktemp -d) && cp -R index.html 404.html icons "$d"/ && wrangler pages deploy "$d" --project-name zarembadev --branch main
```

## Stack

- Vanilla HTML, CSS, JS
- Google Fonts (Inter + JetBrains Mono)
- No build tools, no bundler, no node_modules
