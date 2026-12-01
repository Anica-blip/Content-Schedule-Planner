# ⚙️ SETUP.md
### 3C Content Schedule Planner — Infrastructure & Setup Reference

Last updated: 1 December 2026. Names only; no secret values are kept in this file. Companion to the `3c-content-record-centre` repo's own SETUP.md, because the two apps are connected.

---

## 1. What it is

**Repo:** `Content-Schedule-Planner` (GitHub: Anica-blip).

A social media content calendar (FullCalendar.js, GitHub Pages) connected to the 3C Content Record Centre. The Planner never stores a copy of real content. It stores only the light calendar information — category, format, date, time, platform — and the real Card 1/2/3 content always lives in one place: the Record Centre's R2 storage.

**Why:** one true copy of each piece of content, no duplicate data, and low database cost (a real, stated budget limit).

**Goal, stated plainly:** both repos must be usable by someone without much technical background, beyond changing their own content and details. It should work for anyone who clones it, not only for Chef.

### How the calendar works

- **Eye icon:** clicking it on a calendar card calls the Record Centre Worker live and shows Card 1/2/3 in a read-only popup (`record-popup.js` + `record-card.css`). Nothing is cached; every click is a fresh pull.
- **Calendar-only items:** the "+" toolbar button (`planner-events.js`) adds one-off items that are not Record Centre records: category, date, time and platform(s). They are saved through the same Worker and the same sign-in, as one small JSON file per item in the bucket's `planner-events/` folder. Click a card to edit or delete it.
- **Card for Record Centre items:** button title is the `category`; colour is the format colour (SV `#5e17eb`, LV `#ffbc66`, PC `#03e493`). Month view is a compact card. Week/day view is a 52px square card (category, date as `DD.MM`, time, platform badges and eye icon).
- **Grouping:** every slot (month: one per day; week/day: one per day and time) is one grouped entry, even with a single record. Week/day slots that need more than one row grow in height, measured from the rendered content.
- **Header toolbar:** the toolbar buttons use inline SVG icons in `#4ECDC4`. The floating 💎 button (`#nav-toggle-btn`) is deliberately left as it is. `nav-toggle.css` hides its text with `font-size: 0 !important` and shows the real icon as a `background-image` (`public/none.webp`). If that icon is ever changed, remove the background-image approach first, or the new icon will silently never show.

### Navigation panel and Links Manager

- The slide-out panel (`#nav-panel` in `index.html`) has **10 icons**. Each opens a saved web address in a new tab.
- The addresses are saved on `links-manager.html` (sign in with GitHub, then save, edit or delete each row) into the Supabase table `navigation_links`.
- `js/navigation.js` reads the table when the page loads and attaches each address to its icon. Addresses are held in a private in-memory map and are never written into the page.
- An icon with no saved address does nothing when clicked.

| Position | Icon | Label | Key | Notes |
|---|---|---|---|---|
| 0 | 📮 | Notes | `notes` | Was `memos` / "Memos" until 1 Dec 2026 |
| 1 | 🎤 | Voice Memo | `voice` | |
| 2 | 👥 | Chatroom | `chatroom` | |
| 3 | 💡 | AI Assistant | `ai` | |
| 4 | 🧠 | Projects | `projects` | New on 1 Dec 2026 |
| 5 | 💺 | Supabase | `supabase` | |
| 6 | 🔋 | Cloudflare | `cloudflare` | Was `railway` / "Railway" until 1 Dec 2026 |
| 7 | 🔏 | Password Manager | `password` | |
| 8 | 📱 | Mobile View | `mobile` | Has a separator line above it (`.mobile-view`) |
| 9 | 🔙 | Back to Dashboard | `dashboard` | `href="/"` until an address is saved |

**Changing an icon later:** three places must change together, and the `NAV_MAPPING` position number must match the icon's place in `index.html`:
1. `index.html` — the `<a class="nav-icon">` icon and its `title`
2. `links-manager.html` — the row (`data-emoji`, `data-key`, and the three `onclick` keys)
3. `js/navigation.js` — `NAV_MAPPING` (key → position)

---

## 2. Addresses

| What | Address |
|---|---|
| Live app | `https://anica-blip.github.io/Content-Schedule-Planner/index.html` |
| Sign-in page | `…/login.html` |
| Links Manager | `…/links-manager.html` |
| Record Centre (app) | `https://anica-blip.github.io/3c-content-record-centre/` |
| Record Centre Worker | `https://recordmanagement.threadcommand.center` |
| Supabase project | `https://cgxjqsbrditbteqhdyus.supabase.co` |

---

## 3. External services

| Service | Used for |
|---|---|
| GitHub Pages | Hosting the Planner (static files, no build step) |
| GitHub OAuth | Sign-in. The calendar uses the Record Centre's shared GitHub OAuth App (through the Worker). The Links Manager uses GitHub sign-in through Supabase Auth. |
| Supabase | Project Aurion 3C Mascot (`cgxjqsbrditbteqhdyus`): the `navigation_links` table, and Supabase Auth for the Links Manager |
| Cloudflare | Record Centre Worker (`recordmanagement.threadcommand.center`) and the R2 bucket it reads and writes. Owned by the Record Centre repo, not by this one. |
| jsDelivr CDN | Loads `@supabase/supabase-js@2` and FullCalendar 6.1.19 |

---

## 4. Supabase

Project: **Aurion 3C Mascot** (`cgxjqsbrditbteqhdyus`). The page uses the public anon key from `config.js`; that is safe to be public and needs no rotation.

| Table | Used by | Row Level Security | Who can read / write |
|---|---|---|---|
| `navigation_links` | `js/navigation.js` (read), `js/links-manager.js` (read, save, delete) | On | **Owner-only since 1 Dec 2026.** Four policies for signed-in accounts (select, insert, update, delete), each requiring `is_owner()`; writes also require `auth.uid() = user_id`. Visitors (`anon`) have no access at all. Columns used: `key`, `url`, `user_id`, `updated_at`. The save call uses `onConflict: 'key,user_id'`. |
| `posts`, `platforms` | `js/supabaseAPI.js` | Not checked in this session | **Dormant.** Left from the removed manual-post system; nothing calls them. |

Rows present on 1 Dec 2026 (keys only): `ai`, `cloudflare`, `dashboard`, `notes`, `password`, `projects`, `supabase`, `voice`. No `memos` or `railway` rows remain. There are no rows yet for `chatroom` and `mobile`, so those two icons do nothing until an address is saved.

**Functions:** `is_owner()` (fixed search path, compares the sign-in email with the owner's). It is the owner check for `navigation_links`.

**Migration:** `navigation_links_owner_only`, applied 1 Dec 2026. The files are saved in this repo under `supabase/migrations/` (`20261201141500_navigation_links_owner_only.sql` and its `_rollback.sql`). It was tested first inside a rolled-back transaction: a visitor was refused, another signed-in account saw 0 rows and could not write, and the owner could read all 8 rows, save, update and delete.

---

## 5. Workers

This repo contains **no Worker code and no `wrangler.toml`, on purpose.** The Planner is a second front end for the Record Centre Worker. Records entered in the Record Centre reach the Planner through that Worker, so the Worker, its settings and its deploy all live in the `3c-content-record-centre` repo.

| Item | Value (names only) |
|---|---|
| Worker name | `3ccontentrecordcentre`, reached at `recordmanagement.threadcommand.center` |
| Config and code | `wrangler.toml` and `worker/index.js` in the `3c-content-record-centre` repo |
| Deploy method | Wrangler CLI from the local deploy folder (`wrangler deploy`), as written in the Record Centre SETUP.md. Never GitHub auto-build, never the dashboard editor. |
| R2 bucket | `3c-boardroom-hq` (binding `RECORDS_BUCKET`): records under `record-centre-lists/`, Planner calendar-only items under `planner-events/` |
| Settings used for the Planner | `PLANNER_FRONTEND_URL` (where the token is sent back to the Planner), `EVENTS_PREFIX` |
| Secrets (names only) | `GITHUB_CLIENT_SECRET`, `SESSION_SECRET` — set with `wrangler secret put`, never in a file |
| Who can sign in | One GitHub login only, set in the Worker (`ALLOWED_GITHUB_LOGIN`) |

| Route used by the Planner | Purpose |
|---|---|
| `GET /auth/login?app=planner` | Starts the GitHub sign-in; `?app=planner` tells the Worker to send the token back to the Planner |
| `GET /auth/me` | Checks the sign-in token |
| `GET /api/records`, `GET /api/records/:id` | Calendar references and the Card 1/2/3 popup (read only) |
| `GET/POST /api/events`, `PUT/DELETE /api/events/:id` | Calendar-only items (`planner-events.js`) |

Variables and secrets: none in this repo. `package.json` keeps `deploy` and `dev` scripts that call `wrangler`; they are not used here, because the Worker config is in the Record Centre repo (see above). Leave them as they are.

**Observability (Standard A11):** the Record Centre `wrangler.toml` has no `[observability]` block with `enabled = false`. It is not part of this repo, so it was not changed; to be added the next time that Worker is opened, and the Cloudflare Dashboard setting checked (Settings → Observability).

---

## 6. Login

**Calendar (`index.html`, `login.html`):** the Planner uses the Record Centre's sign-in. `auth.js` sends the user to the Worker's `/auth/login?app=planner`; after GitHub sign-in the Worker returns to the Planner with `#token=…`, which is saved in the browser under the key `3c_session_token` (must match the Record Centre exactly) and sent as a Bearer token. The Sign Out button clears that token.

**Links Manager (`links-manager.html`):** a separate sign-in. It uses GitHub through Supabase Auth, against the Aurion 3C Mascot project, and returns to the page it was started from (`redirectTo` is the current page address).

| Item | Value |
|---|---|
| Supabase project | Aurion 3C Mascot (`cgxjqsbrditbteqhdyus`) |
| Session name (`storageKey`) | Not set; the Supabase default is used (pattern `sb-<app>-login` not applied yet) |
| Redirect URL to allow in Supabase Auth | The Links Manager page address, `…/Content-Schedule-Planner/links-manager.html` |
| Owner check | In the database: `navigation_links` policies require `is_owner()`. A signed-in account that is not the owner sees nothing and cannot save. The Links Manager page itself has no extra guard; it simply shows empty fields and refuses saves for anyone else. |

---

## 7. Deploy

**Website:** commit to the main branch of `Content-Schedule-Planner`; GitHub Pages publishes it. There is no build step.

**Cache versions:** this repo uses semantic-style strings in the file links (for example `?v=1.1.5`), not the Record Centre's whole numbers (`?v=11`). Do not mix the two. Follow the pattern in the file being edited. `index.html` also forces one fresh load per browser session. **Rule: whenever a script or stylesheet changes, raise its `?v=` in the page that loads it.** `navigation.js` is at `?v=1.0.4` since 1 Dec 2026.

**Database changes:** saved as a named migration plus a rollback file in `supabase/migrations/`. Chef or Champ runs them; test inside a rolled-back transaction first.

**Worker:** not deployed from here (see Section 5).

**Live check after a deploy:** open the site, sign in, open the navigation panel and click an icon with a saved address (it should open in a new tab); open a calendar card's eye icon (the popup should show Cards 1, 2 and 3).

---

## 8. Tests

The five Worker checks from the Cooking Lab Standard (A10) apply to the Record Centre Worker and are recorded in its repo. The checks for this repo:

- Navigation panel opens from 💎 and shows 10 icons in the order in Section 1.
- Each icon with a saved address opens that address in a new tab; no address appears in the page HTML (F12 → Elements).
- Links Manager: sign in, save an address, reload, and the field is filled; delete clears it.
- Owner-only database check (run inside a rolled-back transaction): visitor refused; another signed-in account sees 0 rows and cannot save; owner reads, saves, updates and deletes. Passed on 1 Dec 2026.
- Calendar shows Record Centre cards; the eye icon opens the popup.
- Chef's live save: add a calendar-only item with "+", then edit and delete it.

Last checked on 1 Dec 2026 by Chef, after the navigation changes (icons and links working). Code review the same day found the mapping, the icons and the Links Manager rows matching (10, 10 and 10).

---

## 9. Open points

- **`chatroom` and `mobile` have no saved address**, so those two icons do nothing yet.
- **The navigation panel only gets its addresses when the owner has a Supabase session** in the browser (from the Links Manager GitHub sign-in), because the table is now readable only by the owner. On a browser that has not signed in at the Links Manager, the icons do nothing. This is the intended trade-off for keeping the addresses private.
- **Kept as they are, by Chef's decision (1 Dec 2026):** `js/api.js`, `js/card-1.js`, `js/card-2.js`, `js/card-3.js`, `js/icons.js`, `js/numbering.js`, `js/signout.js`, `test-nav.html`, `archive/Untitled`, `archive/invite.ics`, `public/jan-profile.png` and the Wrangler scripts in `package.json`. They are part of the calendar; do not remove or change them without Chef's go.
- **Record Centre repo, for its own next visit:** add `[observability]` with `enabled = false` to its `wrangler.toml` (Standard A11) and check the Dashboard setting. Its SETUP.md "Phase 2" section still describes the Schedule-button bridge as undecided; Chef confirms records entered in the Record Centre appear in the Planner through the Worker.
- **Manual / "random" posts rebuild (paused):** it is undecided whether it continues with the Supabase `posts`/`platforms` tables or follows the Record Centre's plain-JSON pattern (for cost). Do not assume Supabase is the final answer. Calendar-only items (`planner-events.js`) now cover one-off entries. Once Record Centre cards and manual cards sit together again, the manual ones may need separate handling.

---

## 10. Change log

| Date | Change | By |
|---|---|---|
| 1 Dec 2026 | Navigation icons: Memos → Notes (`notes`); Railway → Cloudflare (`cloudflare`); new Projects icon 🧠 (`projects`) added as the 5th icon (position 4); `NAV_MAPPING` now has 10 entries; Links Manager rows and keys updated to match (4 commits, 12:48–13:11 UTC) | Chef (Anica) |
| 1 Dec 2026 | README.md rewritten to the 3C template (section F); SETUP.md rewritten to section G; recorded the sign-in, the `navigation_links` table, the Worker routes used, and open points | Champ (Claude) with Chef |
| 1 Dec 2026 | `navigation_links` made owner-only in Supabase (migration `navigation_links_owner_only`, files in `supabase/migrations/`); `navigation.js` version raised to `?v=1.0.4` in `index.html`; recorded why this repo has no `wrangler.toml` (the Worker lives in `3c-content-record-centre`) and that the leftover files stay | Champ (Claude) with Chef |
| Earlier (before Dec 2026) | Calendar-only items added (`planner-events.js`); card popup and week/day card sizing work; duplicate FullCalendar CSS removed; manual-post system removed; toolbar emoji buttons replaced by inline SVG | Chef and Champ |

---

**3C Thread To Success™**
*Think Smarter, Not Harder — Zero Shortcuts*
