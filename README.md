# 📅 3C Content Schedule Planner

> ⚖️ This repository is protected under a binding [Legal Disclaimer](./LEGAL_DISCLAIMER.md) that governs all use, cloning, and forking from the date of inception. Please read before use.

> A content calendar for the 3C ecosystem: it shows scheduled 3C content, live from the 3C Content Record Centre, in month, week and day views. Live at https://anica-blip.github.io/Content-Schedule-Planner/index.html

---

**⚠️ Intellectual Property Notice**
This repository is open source under the MIT License — the code skeleton is free to clone and adapt.
The 3C Thread To Success™ brand, including its name, structure, characters (Caelum, Aurion, Jan, Casey, Anica), persona system (Falcon, Panther, Wolf, Lion), philosophy, and overall ecosystem identity remains the intellectual property of the creator and is **not** included in this license.
Commercial use of the brand or replication of the ecosystem identity is not permitted without permission.

---

## 🎭 The 3C Ecosystem

This project is part of a larger system built around five core identities:

**Aurion** → Engagement & Experience — 3C Mascot, community voice, diamond-energy guide
**Caelum** → Structure & Direction — Chief Advisor, PR Manager, Brand Integrity Officer
**Jan** → Clarity & Support — Writing & Editorial Support, Lifeline Mentor & Anchor
**Casey** → Story & Play — Creative Director, Lifeline Playmaker & Ace Maven
**Anica (Founder)** → Authority & Vision — Systems Strategist, Project Architect, the Chef

Together, they create a balanced environment for growth, learning, and progression.

---

## 📅 What Is the 3C Content Schedule Planner?

The Planner is a FullCalendar-based content calendar for Chef. Content is written and kept in the 3C Content Record Centre; the Planner shows when each piece is scheduled. Sign-in is required.

What is inside:

- 📅 **Month, week and day views** — each view is sized for what it needs to show (week and day are more compact and detailed than month)
- 🔗 **Live Record Centre link** — the Planner never keeps a copy of real content. Each calendar entry holds only a light reference (category, format, date, time, platform). The full content (Cards 1, 2 and 3) is fetched live from the Record Centre only when opened
- 👁️ **Read-only content popup** — the eye icon on a card opens a view-only copy of Card 1 (details), Card 2 (production notes) and Card 3 (distribution)
- ➕ **Calendar-only items** — the "+" button in the toolbar adds one-off items that are not Record Centre records (category, date, time and platform only), which can be edited or deleted from the calendar
- 🧩 **Grouped same-time cards** — each calendar slot is one grouped entry, even when it holds several records
- 🧭 **Navigation panel** — the 💎 button opens a slide-out panel of 10 icons that open Chef's own tools in a new tab (see the table below)
- 🔗 **Links Manager** — a sign-in page where Chef saves, edits or deletes the web address behind each navigation icon
- 🌐 **Platform badges** — Telegram, YouTube, TikTok and Pinterest, colour-coded to match the Record Centre
- 📱 **Responsive design** — desktop, tablet and mobile

**Not currently in this repo:** the old manual post creation and drag-to-reschedule. They belonged to an older scheduling system that conflicted with the Record Centre link, so they were removed. Calendar-only items (above) now cover one-off entries.

---

## ⚙️ How It Is Built

| Part | What is used |
|---|---|
| Front end | HTML5, CSS3, vanilla JavaScript (no build step), FullCalendar.js v6.1.19 |
| Database | Supabase project Aurion 3C Mascot (`navigation_links` table for the navigation panel; older `posts` and `platforms` tables are unused) |
| Files (R2) | Record Centre bucket, read live; Calendar-only items are saved there as one small JSON file each, in the `planner-events/` folder |
| Workers | Record Centre Worker (`3ccontentrecordcentre`) at `recordmanagement.threadcommand.center`: login, records and calendar-only items. Its code and `wrangler.toml` live in the `3c-content-record-centre` repo, which is why there is no `wrangler.toml` here |
| Hosting | GitHub Pages |
| Admin access | GitHub sign-in: the calendar uses the Record Centre sign-in; the Links Manager uses a Supabase GitHub sign-in |

Full detail, with names only and no secret values, is in [SETUP.md](SETUP.md).

### 🧭 Navigation panel

The panel has 10 icons, in this order. The web address behind each icon is saved in the Links Manager and loaded from the database when the page opens. An icon with no saved address does nothing when clicked.

| # | Icon | Label | Key saved in the database |
|---|---|---|---|
| 1 | 📮 | Notes | `notes` |
| 2 | 🎤 | Voice Memo | `voice` |
| 3 | 👥 | Chatroom | `chatroom` |
| 4 | 💡 | AI Assistant | `ai` |
| 5 | 🧠 | Projects | `projects` |
| 6 | 💺 | Supabase | `supabase` |
| 7 | 🔋 | Cloudflare | `cloudflare` |
| 8 | 🔏 | Password Manager | `password` |
| 9 | 📱 | Mobile View | `mobile` |
| 10 | 🔙 | Back to Dashboard | `dashboard` |

If an icon is added, moved or renamed, three places must change together: `index.html` (the icon), `links-manager.html` (the row and its key) and `NAV_MAPPING` in `js/navigation.js` (the position). The position in the mapping must match the icon's place in `index.html`.

### 🎨 Look and feel

- Dark purple theme: `#1a0b2e` (background), `#2d1b4e` (cards), `#9b59b6` (buttons), `#b19cd9` (titles)
- Toolbar icons: inline SVG in `#4ECDC4`
- Record card popup (`record-card.css`, styled on its own): violet `#5e17eb` (SV), orange `#ffbc66` (LV), turquoise `#03e493` (PC); writing panel in cream `#f1f1cb` with blue `#233dff` text

### 📁 Project structure

```
Content-Schedule-Planner/
├── index.html              # Calendar page and navigation panel
├── login.html              # Sign-in page (Record Centre GitHub sign-in)
├── links-manager.html      # Links Manager: saves the navigation icon addresses
├── config.js               # Supabase address and public anon key
├── css/
│   ├── styles.css          # Main theme and FullCalendar overrides
│   ├── record-card.css     # Read-only Card 1/2/3 popup
│   ├── navigation.css      # Slide-out navigation panel
│   └── nav-toggle.css      # 💎 toggle button
├── js/
│   ├── auth.js             # Record Centre session handling
│   ├── supabaseAPI.js      # Supabase client (older posts/platforms code is dormant)
│   ├── app.js              # Calendar, Record Centre fetch and card layout
│   ├── planner-events.js   # Calendar-only items (add, edit, delete)
│   ├── navigation.js       # Navigation panel: loads icon addresses, NAV_MAPPING
│   ├── links-manager.js    # Links Manager sign-in, save and delete
│   ├── record-popup.js     # Read-only Card 1/2/3 popup
│   └── api.js, card-1.js, card-2.js, card-3.js, icons.js, numbering.js, signout.js
│                           # Supporting calendar files, kept as they are
├── public/                 # Logo, favicon, toggle background image and other images
├── supabase/migrations/    # Saved database changes, each with a rollback file
├── archive/                # Kept calendar files (invite.ics and one more)
├── test-nav.html           # Kept test page
├── LEGAL_DISCLAIMER.md
├── SETUP.md
└── README.md
```

### 🔗 How content gets to the calendar

1. Content is created and edited in the 3C Content Record Centre.
2. The Planner shows a light reference for each slot: category, format, date, time and platform.
3. The eye icon asks the Record Centre Worker for the full record, live, and shows Cards 1, 2 and 3. Nothing is stored in the Planner.
4. Sign-in is shared with the Record Centre (same GitHub sign-in), so there is no second login for the calendar.

---

## 🔐 Security and Privacy

- **Calendar and content:** reading Record Centre content and calendar-only items needs Chef's GitHub sign-in. The sign-in token is checked by the Worker on every request.
- **Navigation addresses:** saved in Supabase with Row Level Security on and owner-only rules. Only the owner's sign-in can read or change them; visitors and any other account get nothing. The addresses are kept in memory only and are never written into the page, so they cannot be read from the page's HTML.
- **Links Manager:** needs a GitHub sign-in before anything can be read or saved.
- **Public key:** the Supabase anon key in `config.js` is public by design. No secret keys or passwords are kept in this repository.

---

## 📖 Documentation

- [SETUP.md](SETUP.md) — every outside connection, the sign-in, deploy steps, tests, open points and the change log
- [LEGAL_DISCLAIMER.md](LEGAL_DISCLAIMER.md) — the legal notice that governs this repository

---

## 🎨 Credits

*Designed and Built with ❤️ by Claude (Anthropic) × Chef Anica · 3C Thread To Success™ Cooking Lab* 🧪👨‍🍳

*"Think Smarter, Not Harder — Zero Shortcuts"*

---

## 👤 Creator

**Anica-blip ("Chef")**
Founder of 3C Thread To Success™ ("Cooking Lab")
Independent Creator | Community Builder

---

## 🧠 Philosophy

*"Think it. Do it. Own it."*

This project was built from vision, persistence, and a commitment to creating meaningful and structured experiences — even with minimal resources. The Planner exists so that Chef can see the whole content week at a glance, with every tool one tap away.
