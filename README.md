# [zaremba.dev](https://zaremba.dev)

A static single-page site showcasing the third-party Mac applications I use daily. Built as a single `index.html` with zero dependencies and no build step.

## Hosting

Deployed on [Cloudflare Pages](https://pages.cloudflare.com) as a Direct Upload project, so pushing doesn't deploy. Deploy with wrangler:

```sh
d=$(mktemp -d) && cp index.html "$d"/ && wrangler pages deploy "$d" --project-name zarembadev --branch main
```

## Stack

- Vanilla HTML, CSS, JS
- Google Fonts (Inter + JetBrains Mono)
- No build tools, no bundler, no node_modules
