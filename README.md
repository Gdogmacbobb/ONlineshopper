# Archive Shopper

A browser-based vintage fashion watchlist and matching prototype.

## Deploy the demo
Import this public repository into Vercel, select the Other framework preset, leave the build command empty and set the output directory to `.`. Alternatively enable GitHub Pages from the main branch root. No build dependencies or credentials are needed for this static demo.

## Current status
The frontend stores preferences locally in the browser, matches fictional listings and previews a simulated notification. It does not send messages, scrape marketplaces or connect to a hosted database. Sample data are labeled in the UI.

## Database setup (not yet applied)
Target: Supabase project `anvpojpyaglsnemcqkis`. Review `supabase/setup.sql`, run it in that project's SQL editor after confirming permissions, and expose only the required `archive_shopper` schema in Data API settings if using the Data API. Enable authentication and use only a publishable key in the browser. Never commit privileged keys. The schema includes owner-based RLS, normalized preference tuples, listings, a match view and deduplicated alerts. The SQL has not been tested on the hosted project. Do not erase unrelated data; inspect and back up before any reset.

## Remaining integrations
Connect Supabase Auth and the frontend to the schema, implement an authorized marketplace feed or compliant scraper with verified provenance, and run server-side WhatsApp delivery with explicit user opt-in and Twilio secrets stored privately. No live marketplace integration or delivery has been verified.
