# Archive Shopper

Vintage fashion watchlist and matching prototype.

**Public demo:** https://archive-shopper.foundsome-launch.workers.dev/

## Current status
Responsive static frontend deployed to Cloudflare Workers, with browser-local watchlists and optional Supabase Auth and database persistence. Eight fictional sample listings are seeded in the hosted database. Users can import their own marketplace listing URLs, manually supplying title, price, designer, category and decade; signed-in imports are private database records. Marketplace scraping and WhatsApp delivery are not live; the listing simulation and alert preview are explicitly labeled. Anonymous guest authentication and cloud save/load verified end-to-end in a remote browser: 3 preferences saved and loaded, with persisted rows independently confirmed in PostgreSQL.

## Database
Dedicated Archive Shopper project: `ruebfzfmrotzrutvauqo`. `supabase/setup.sql` contains the schema, policies, atomic preference replacement function and sample data for a clean project. The schema has been applied and read back. Apply `supabase/manual_listing_ingestion.sql` after setup for private user imports. Only authenticated users can write their own preferences and manually imported listings; global listings are read-only to authenticated users. Database transaction tests passed for preference save, matching, cross-user isolation, private imports and blocked cross-owner writes. Test data was rolled back. The browser uses a publishable key, not a service role key. Guest sign-in is enabled and verified on the dedicated project. Configure CAPTCHA/rate limiting before broader public rollout. Email registration may require confirmation. Save replaces the signed-in user's cloud watchlist. No password or access token is stored persistently by the app.

## Marketplace access
The marketplace terms restrict automated extraction without permission. The prototype links to marketplaces and accepts user-provided metadata instead. Automated monitoring requires an authorized feed or permission; user-entered listing details are not independently verified.

## Hosting
`index.html` is the standalone frontend; `deployment/worker.js` is the deployed Worker source (regenerate it when changing HTML). The live deployment is independent from GitHub; commits do not automatically redeploy. Do not publish secrets. For Vercel or GitHub Pages, serve the root index.html with no build step. For production, configure auth redirect URLs, abuse protections, actual authorized marketplace feeds and a server-side notification service with consent and deduplication.

## Demo steps
Open the public demo, select the sample watchlist, expand Cloud watchlist, choose guest sign-in, save the watchlist, and load it again. The simulated scan demonstrates matching and a notification preview; actual marketplace monitoring and WhatsApp delivery remain future integrations.
