# Site Change Register — Armstrong Dematic · Controls & R&D

A single-page tool to record site changes (PLC / commissioning) by **segment** (RGV, 4D, SRM, NBS, HDPS) and **project code**.

## Pages
- **Dashboard** – totals, status split, changes by segment, last 6 months, alerts, recent changes
- **Change Log** – segment cards, project-code pills, entries, add/edit form, Project PDF report
- **Setup** – manage segments and project codes, Excel export, backup / restore

## Files
| File | Purpose |
|---|---|
| `index.html` | The whole application (open this in a browser) |
| `serve.py` | Optional local server (`python serve.py`) – not needed for GitHub |
| `supabase_schema.sql` | Database tables for the shared-data version (Supabase) |
| `.nojekyll` | Tells GitHub Pages to serve files as they are |

## Publish with GitHub Pages
1. Create a new repository on github.com (name e.g. `site-change-register`).
2. Upload all files from this folder (**Add file → Upload files**), then **Commit changes**.
3. **Settings → Pages → Source: Deploy from a branch → main → / (root) → Save**.
4. After 1–2 minutes your link is `https://<your-username>.github.io/<repo-name>/`.

## Important
- Right now records are saved in **each person's own browser** (local storage). Use **Setup → Backup JSON** regularly.
- For one shared register for the whole team, connect the page to Supabase (see `supabase_schema.sql`).
- Do not put secret keys in this repository. Only the Supabase *publishable* key belongs in the page.
