# Archive Shopper

Vintage fashion watchlist and matching prototype.

**Public demo:** https://archive-shopper.foundsome-launch.workers.dev/

## Current status
Responsive static frontend deployed to Cloudflare Workers, with browser-local watchlists and optional Supabase Auth and database persistence. Eight fictional sample listings are seeded in the hosted database. Marketplace scraping and WhatsApp delivery are not live; the listing simulation and alert preview are explicitly labeled. Cloud signup and save/load code are deployed but end-to-end browser authentication has not been independently verified.

## Database
Dedicated Archive Shopper project: `ruebfzfmrotzrutvauqo`. `supabase/setup.sql` contains the schema, policies, atomic preference replacement function and sample data for a clean project. The schema has been applied and read back. Only authenticated users can write their own preferences; public listings are read-only for authenticated users. The browser uses a publishable key, not a service role key. Guest sign-in depends on enabling anonymous auth in the Supabase dashboard. Email registration may require confirmation. Save replaces the signed-in user's cloud watchlist. No password or access token is stored persistently by the app.

## Hosting
`index.html` is the standalone frontend; `deployment/worker.js` is the deployed Worker source (regenerate it when changing HTML). The live deployment is independent from GitHub; commits do not automatically redeploy. Do not publish secrets. For Vercel or GitHub Pages, serve the root index.html with no build step. For production, configure auth redirect URLs, abuse protections, actual authorized marketplace feeds and a server-side notification service with consent and deduplication.
