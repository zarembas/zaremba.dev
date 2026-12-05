# zaremba.dev

Single-page static site at https://zaremba.dev listing the third-party Mac apps I use. It all lives in `index.html`: CSS in the `<style>` block, and a script at the bottom that holds the data (`CATS`, `UPDATES`, `APPS`) and builds the cards, filters, stats and "What's changed" panel from it. There's no build step and there are no dependencies.

## Hosting

- Cloudflare Pages project `zarembadev` (`zarembadev.pages.dev`). DNS for zaremba.dev is on Cloudflare.
- It's a Direct Upload project, so pushing to GitHub doesn't deploy. Cloudflare can't switch an existing project to Git integration.
- Deploy with wrangler from a temp folder that holds only the site files. Deploying the repo root would publish README.md and CLAUDE.md. Pass `--branch main`, because otherwise wrangler takes the current git branch and makes a preview deployment instead of production:
  ```sh
  d=$(mktemp -d) && cp index.html "$d"/ && wrangler pages deploy "$d" --project-name zarembadev --branch main
  ```
- `www.zaremba.dev` 301-redirects to the apex. That's a zone redirect rule plus a proxied placeholder A record (`192.0.2.1`).
- Web Analytics is on with auto-install, so Pages adds the beacon script on deploy. The zone's Traffic analytics count every request, and most of it is bots probing paths like `/wp-login.php` and `/.env`.
- Use the `cf` CLI for Cloudflare API tasks and `wrangler` for deploys. Both are installed globally through mise and logged in with OAuth.
- Preview locally with `open index.html` or `python3 -m http.server`.

## Editing the app list

- Only third-party apps. Leave out Apple's built-in apps, and work-only tools (Linear, Notion, Office, Teams, Check Point and so on).
- Only edit the data; counts, sorting, filters and badges are generated.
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
