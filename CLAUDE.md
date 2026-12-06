# zaremba.dev

Single-page static site at https://zaremba.dev listing the third-party Mac apps I use. The page lives in `index.html`: CSS in the `<style>` block, and a script at the bottom that holds the data (`CATS`, `UPDATES`, `APPS`) and builds the cards, filters, stats and "What's changed" panel from it. App icons are in `icons/`, and `404.html` handles unknown paths. There's no build step and there are no dependencies.

## Hosting

- Cloudflare Pages project `zarembadev` (`zarembadev.pages.dev`). DNS for zaremba.dev is on Cloudflare.
- It's a Direct Upload project, so pushing to GitHub doesn't deploy. Cloudflare can't switch an existing project to Git integration.
- Deploy with wrangler from a temp folder that holds only the site files (`index.html`, `404.html` and `icons/`). Deploying the repo root would publish README.md and CLAUDE.md. Pass `--branch main`, because otherwise wrangler takes the current git branch and makes a preview deployment instead of production:
  ```sh
  d=$(mktemp -d) && cp -R index.html 404.html icons "$d"/ && wrangler pages deploy "$d" --project-name zarembadev --branch main
  ```
- `www.zaremba.dev` 301-redirects to the apex. That's a zone redirect rule plus a proxied placeholder A record (`192.0.2.1`).
- Web Analytics is on with auto-install for all visitors. It was switched from the free-plan mode that left out UK, EU and Swiss visitors on 6 Dec 2026. Cloudflare injects the beacon at the edge, so it isn't in `index.html`. The zone's Traffic analytics count every request, and most of it is bots probing paths like `/wp-login.php` and `/.env`.
- Unknown paths get `404.html` with a 404 status. Without that file, Pages would serve the homepage for every path.
- Use the `cf` CLI for Cloudflare API tasks and `wrangler` for deploys. Both are installed globally through mise and logged in with OAuth.
- Preview locally with `open index.html` or `python3 -m http.server`.

## Editing the app list

- Only third-party apps. Leave out Apple's built-in apps.
- Installed apps I've decided to leave out, so don't suggest them again: Linear, Notion, Teams, Word, Excel, PowerPoint, Check Point SASE, Docker, Homebrew, Logi Options+, the iTerm plugins, Conductor, Postman, Maccy, Shottr, Claude Usage, NearDrop, TablePlus, MacBot. Outlook and OneNote stay on the site.
- Only edit the data; counts, sorting, filters and badges are generated.
- App icons are `icons/<slug>.webp`, taken from the installed apps. After adding apps, run `swift scripts/app-icons.swift` from the repo root (`--force` redoes all of them). It needs `cwebp`. If the `.app` name differs from the card title, add it to the script's `appNames` map. Without an icon file, the card falls back to the `icon` emoji.
- Each update gets a new entry at the top of `UPDATES` with its date, plus `switched`, `renamed` and `removed` lists where they apply.
- An app added in an update gets `since` set to that update's date. It shows a "New" badge until the next update.
- Optional app fields: `replaced` (the app it took over from), `formerly` (old name) and `trying` (a note for an app on trial, shown with a "Trying" badge).
- A new category only needs an entry in `CATS`.
- The script logs a console warning if an app's category or `since` date, or a switched/renamed target, doesn't match.
- To find drift, list `/Applications` and `~/Applications`, skip bundle IDs starting with `com.apple.`, and compare with `APPS`. Spotlight's `kMDItemLastUsedDate` and `kMDItemUseCount` (via `mdls`) show how much each app is used, but menu bar apps often have no data.

## Writing style

- Write the bio in my voice and the app copy in a neutral voice. Don't describe me in the third person or guess things about me from the app list (for example "Having both X and Y suggests…").
- Don't call me a software developer. I'm also a business owner, so keep it vague.
- Say "on this machine", not "on my dock". I only keep open apps in the Dock.
