# UI Agent Memory — Who Is The Villain?

_This file is loaded into every /ui session. Keep it under 150 lines._

## Design System (established)
- Primary bg: `$primary-purple: #3d2766` (dark purple page background)
- Accent: `$accent-yellow: #f4d03f` (badges, highlights, CTAs)
- Cards: white (`$bg-white`) floating on dark purple — radius 16px, box-shadow 0 2px 8px rgba(0,0,0,0.06)
- Font: Rubik throughout — already imported via Google Fonts in layout
- Verdict colours defined in `_colors.scss`; badge CSS classes in `_deeds.scss`

## Pages Status
_Update this as pages are redesigned._

- [ ] Home (`pages/home`) — hero, stats, trending, deed of day — basic implementation in place
- [ ] Deed show (`deeds/show`) — verdict badge, score bar, chat panel, vote buttons
- [ ] Deed index (`deeds/index`) — browse / search
- [ ] Dashboard (`pages/dashboard`) — user's own deeds
- [x] Leaderboard (`pages/leaderboard`) — podium redesign done (2026-05-25): top 3 in `.podium` columns (2nd-1st-3rd order), rank 4+ in `.leaderboard-list` rows
- [ ] Deed new form (`deeds/new`) — confession form
- [ ] Navbar (`shared/_navbar_villain`) — branding, nav links, avatar
