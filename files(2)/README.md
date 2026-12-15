# Site Change Register — Armstrong Dematic · Controls & R&D

Change-control register for PLC / commissioning work. Changes are recorded **per project code and segment** (RGV, 4D, SRM, NBS, HDPS) and shown **day by day**.

## Pages
- **Dashboard** – totals, status split, changes by segment, last 6 months, alerts, projects, recent changes
- **Projects** – one page per project code: all changes grouped by date (Today / Yesterday / …), segment filter, Project PDF, Daily report
- **Change Log** – segment cards, project-code pills, add / edit form
- **Setup** – your name and approver access, shared database, segments, project codes, Excel export, backup

## Controls built in
- Automatic change ID (CR-year-number) and status flow: Draft → In Review → Approved → Implemented → Verified (or Rejected)
- Backup file / location and rollback procedure recorded for every change; Open point reference (OP-###)
- **Audit trail**: who created / edited / changed status, and when
- **Approver rules**: only an approver can set Approved / Verified / Rejected; Verified needs all 4 checks ticked
- **Locked records**: a Verified record cannot be edited or deleted except by an approver
- PDF: project report and daily report (A4, with signature lines)

## Files
| File | Purpose |
|---|---|
| `index.html` | The whole application |
| `serve.py` | Optional local server (`python serve.py`) |
| `supabase_schema.sql` | Database tables for the shared (team) version |
| `.nojekyll` | Tells GitHub Pages to serve files as they are |

## Publish with GitHub Pages
1. New repository on github.com, upload all files, commit.
2. **Settings → Pages → Deploy from a branch → main → / (root) → Save**.
3. Link: `https://<your-username>.github.io/<repo-name>/`

## Login and shared database (Supabase)
1. Supabase: create a project. SQL Editor -> run `supabase_schema.sql` (tables, sign-in-only access, approver rules).
2. Authentication -> Users -> Add user: create one user (email + password) for each person. Tick "Auto Confirm User".
3. Run the "Users" lines at the bottom of the SQL file to give each person a name, and approver role where needed.
4. Authentication -> Sign In / Providers -> Email: turn OFF "Allow new users to sign up".
5. Project Settings -> API: copy the **Project URL** and the **publishable (anon) key**.
6. In `index.html` (GitHub: open the file -> pencil icon) find the line near the top:
   `var CFG={url:'',key:''};`
   and paste the values between the quotes, then Commit changes.
7. Open the site. People now see a sign-in page first. The header shows the name and role, and **Sign out**.

Until step 6 is done, the page shows "Sign-in is not switched on yet" with an *Open without login* button.

## Important
- Use only the **publishable** key in `index.html`. Never the secret / service_role key.
- Passwords are checked by Supabase. The database refuses requests from anyone who is not signed in.
- Roles: approver = can set Approved / Verified / Rejected and edit or delete Verified records. Engineer = everyone else. These rules are also enforced inside the database.
- Sign out clears the saved records from that browser, which matters on shared PCs.
- If two people edit the same record at the same moment, the latest save wins. Photos make records large, so keep them reasonable.
- Confirm with IT that hosting project data on Supabase is allowed.
