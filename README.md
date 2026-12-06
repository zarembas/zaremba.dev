# [zaremba.dev](https://zaremba.dev)

A static single-page site showcasing the third-party Mac applications I use daily. Built as a single `index.html` with zero dependencies and no build step. Everything that gets published is in `public/`. App icons are pulled from the installed apps with `swift scripts/app-icons.swift`.

## Hosting

Deployed on [Cloudflare Pages](https://pages.cloudflare.com) as a Direct Upload project, so pushing doesn't deploy. Deploy with wrangler:

```sh
wrangler pages deploy public --project-name zarembadev --branch main
```

## Stack

- Vanilla HTML, CSS, JS
- Self-hosted Inter and JetBrains Mono (SIL Open Font License)
- No build tools, no bundler, no node_modules
