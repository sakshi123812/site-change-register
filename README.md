# Site Change Register — Armstrong Dematic · Automation & R&D

Change-control register for PLC / commissioning work. Changes are recorded **per project code and segment** (RGV, 4D, SRM, NBS, HDPS) and shown **day by day**. Two teams use it: **Automation** and **R&D**.

## Teams and what each one sees
| | Automation | R&D |
|---|---|---|
| Sign in | Choose **AUTOMATION** on the login page | Choose **R&D** on the login page |
| Sees records of | Automation **and** R&D | R&D only |
| Sees activity of | Automation **and** R&D | R&D only |
| Can add / edit / delete | Automation records | R&D records |
| R&D records | View only (badge **R&D**, "view only for Automation") | Full access |

Every record shows **Added by** (name, date, time) and its team. The change ID shows the team: `CR-A-2026-001` (Automation), `CR-R-2026-001` (R&D).

Automation users have a **team filter** in the header (All teams / Automation only / R&D only). The dashboard then shows separate counts for Automation and R&D changes.

## Pages
- **Dashboard** – totals, status split, changes by segment, last 6 months, alerts, projects, recent changes (with "added by")
- **Projects** – one page per project code: all changes grouped by date, segment filter, Project PDF, Daily report
- **Change Log** – segment cards, project-code pills, add / edit form
- **Activity Log** – every action with **name, team, date and time**: Created, Edited (which fields), Status (old → new), Deleted. Search, filter by action / team / date, export to CSV. Click a record ID to open it.
- **Setup** – name and team (local mode only), shared database, segments, project codes, Excel export, backup

## Controls built in
- Automatic change ID per team and status flow: Draft → In Review → Implemented → Verified (or Rejected). No approval step.
- Backup file / location and rollback procedure recorded for every change; Open point reference (OP-###)
- **Activity log**: who created / edited / changed status / deleted, and when. With the shared database the log cannot be edited or deleted, and the database itself writes the signed-in person's name, e-mail and team into each entry.
- **Verified**: needs all 4 verification checks ticked; the name of the person who set Verified is saved as **Verified by**
- **Team rules** are also enforced inside the database (see `supabase_schema.sql`)
- PDF: project report and daily report (A4, with signature lines)

## Files
| File | Purpose |
|---|---|
| `index.html` | The whole application |
| `supabase_schema.sql` | Database tables, team rules and activity log for the shared (team) version |

## Publish with GitHub Pages
1. New repository on github.com, upload all files, commit.
2. **Settings → Pages → Deploy from a branch → main → / (root) → Save**.
3. Link: `https://<your-username>.github.io/<repo-name>/`

## Login and shared database (Supabase)
1. Supabase: create a project. SQL Editor → run `supabase_schema.sql` (tables, team rules, activity log). Running it again on an existing database is safe.
2. Authentication → Users → Add user: create one user (email + password) for each person. Tick "Auto Confirm User".
3. Run the **Users** lines at the bottom of the SQL file for each person: their **name**, and their **team** (`automation` or `rnd`).
4. Authentication → Sign In / Providers → Email: turn OFF "Allow new users to sign up".
5. Project Settings → API: copy the **Project URL** and the **publishable (anon) key**.
6. In `index.html` find the line near the top of the script:
   `var CFG={url:'',key:''};`
   and paste the values between the quotes, then commit.
7. Open the site. People choose **Automation** or **R&D**, then sign in with e-mail and password. If they choose the wrong team the page tells them which team their account belongs to.

Until step 6 is done the page works **on one PC only**: choose the team, type your name and press *Open without login*. In this mode the team is only a convenience — anyone using that PC can change them. Use the Supabase login for real access control.

## Already using the shared database?
If the old `supabase_schema.sql` (with approvers) was already run, open Supabase → SQL Editor and run `remove_approval.sql` once. Otherwise the database will still refuse Verified / Rejected from non-approvers.

## Important
- Use only the **publishable** key in `index.html`. Never the secret / service_role key.
- Passwords are checked by Supabase. The database refuses requests from anyone who is not signed in.
- A person's team and role are set by the administrator in Supabase; they cannot change them in the page. After a change they must sign out and in again.
- Records created before this version have no team; they are treated as **R&D** (visible to both teams). See the last SQL line to set this in the database.
- Sign out clears the saved records from that browser, which matters on shared PCs.
- If two people edit the same record at the same moment, the latest save wins. Photos make records large, so keep them reasonable.
- Confirm with IT that hosting project data on Supabase is allowed.
