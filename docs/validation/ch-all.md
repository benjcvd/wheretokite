# Switzerland check (WHE-501, second pass WHE-576)

**Superseded by [complete-switzerland.md](complete-switzerland.md) (WHE-593, 24 Dec 2026).**

Dates: 2026-12-11 (first pass), 2026-12-23 (second pass). Scope: `tools/spots/CH.csv`.
Live spots 2 → 4 (free 1 → 2, Pro 1 → 2), archived 2 → 1 (Yvonand revived).
Past work: [central-lakes.md](central-lakes.md) (WHE-199). 10 web searches this pass.

## Rows

| Spot | Verdict | What was checked |
|---|---|---|
| Silvaplana (free) | ok, note updated | Commune page [silvaplana.ch](https://silvaplana.ch/en/aktivitaten/kitesurfen): Swiss Kitesurf dues, IKO/VDWS card, insurance, official entry/exit points only, windsurf zone closed to kites, summer 2026 hours 15 May–15 Sept. Another guide says end of May to early October. No dated ban encoded (hours of the kite zone, not a ban text) |
| Urnersee – Isleten (Pro) | ok, note updated | Canton Uri text dated 1 Nov 2023 ([ur.ch](https://www.ur.ch/publikationen/7719)): launch delta unusable 15 Jun–31 Aug, otherwise water-start 150 m out. Ban `06-15..08-31` stays. Pin is still a car park |
| Lac de Neuchâtel – Yvonand | **revived, free** | Archive reason was wrong. The Association Romande de Kitesurf runs a beach plan ([kitesurf.ch/yvonand](https://www.kitesurf.ch/yvonand)): open 16 Aug–14 June, beach sign in the PDF says kite ban 15 Jun–15 Aug, bird reserve and swimmers' zone inside yellow buoys. Second source: [Let's Kite](https://letskite.ch/spots/10/kitesurf/yvonand), the guide the association endorses. Pin `osm:w156002725` is a beach tagged `sport=kitesurfing`, faces NNW, Apple Maps agrees. Ban `06-15..08-15` encoded |
| Lac de Neuchâtel – Portalban | **added, Pro** | Fribourg ordinance 2015_135 allows kiting on Lake Neuchâtel outside bird zones ([canton press release](https://www.fr.ch/dsjs/actualites/la-pratique-du-kitesurf-est-desormais-autorisee-sur-quatre-lacs-fribourgeois-moyennant-certaines-zones-dinterdiction-pour-preserver-lavifaune)). Swisskite-Club Portalban at the harbour ([club](https://www.swisskite.club/event-list), [Estavayer-Payerne tourism](https://www.estavayer-payerne.ch/fr/P12745/swisskite-club-portalban)), King of the Lake race yearly, [Let's Kite](https://letskite.ch/en/spots/15/kitesurf/portalban). Pin = OSM beach `w462831205`, faces NW, Apple Maps agrees. Official launch is a small beach by the harbour, not the swimming beach |
| Urnersee – Flüelen | archived (unchanged) | Ban zone in the Uri regulation |

## Vaud 2023 regulation (read)
The file linked from vd.ch is a *draft* amending the 2016 kite rule (the CE decision page says "no change to current use"). Kiting is allowed on Lake Geneva, Neuchâtel and Joux except inside yellow-buoy zones, within 100 m of harbours and landing stages, and in OROEM bird reserves; every other Vaud lake and any water under 2 km² is banned. **Communes** now set the authorised start and arrival corridors on their shores. So Lake Geneva is legal on the water, but a rider needs a commune corridor, and I found none published.

## Left out, with reasons
- **Lake Geneva, Vaud (Promenthoux, Tannay, Morges, Boiron, St-Prex…):** only spot-guide pages. A 20 Minutes article says Promenthoux point is an OROEM reserve where kiting is prohibited. No commune corridor found. Worst case: not added.
- **Lake Geneva, Geneva:** kiting banned on the lake downstream of the Vengeron–Tour-Carrée line and near landing stages; riders from the shore are only tolerated; a petition asks for corridors ([TdG](https://www.tdg.ch/tolere-sans-letre-le-kitesurf-defend-sa-place-sur-les-rives-du-leman-918564604220)). Not added.
- **La Tène / Nid-du-Crô, Cudrefin, Estavayer, Chez-le-Bart:** guide pages only, tiny or unclear launch zones, no school or club page. Not added.
- **Lake Constance, Romanshorn (TG):** Thurgau decision of 3 Feb 2020 allows kiting 15 Mar–15 Nov on the Obersee from Güttingen to Romanshorn Schlossberg, entries Surfwiese and Hundewiese ([kapo.tg.ch](https://kapo.tg.ch/public/upload/assets/95580/Merkblatt%20Kitesurfen%202020.pdf), Tagblatt). The decision was appealed and extended by two years; I could not confirm it holds in 2026, and a spot guide says kiting is not allowed. Not added until confirmed. Closest legal-looking spot for Zurich riders: worth a follow-up card.
- **Maggiore (Ticino):** Ticino law 781.110 art. 7 bans kites in the Locarno gulf (Maggia mouth–Minusio) and Ascona gulf, on boat routes and within 150 m of jetties. No school or authorised launch found. Not added.
- **Walensee:** not researched this pass (10-search cap used on Vaud, Fribourg, Uri, Thurgau, Ticino). Still open.

## Windy and satellite
- **Windy: not done.** The kite layer did not display in Chrome this session (flight-tracker layer showed instead). Per method I did not fiddle with its layer menu.
- **Satellite: not done.** Pins checked by the build only (distance to shore 10–30 m, Apple Maps agrees 4/4).

## Searches from Geneva, Lausanne, Zurich, Bern
Not run in the app (no simulator session here). By catalogue: Geneva and Lausanne now reach Yvonand (about 1 h) and Portalban; Bern reaches both within about 1 h; Zurich reaches Isleten (closed in summer) and Silvaplana only. France across the border (Annecy and Bourget lakes) belongs to the France cards.

## Build
`build_spots.py --curated tools/spots/CH.csv`: exit 0, no PROBLEMS, Apple Maps agrees 4, Silvaplana snapped to the SSE shore (expected).

## Third pass (WHE-587, 2026-12-24)
Live spots 4 → 5 (Pro 2 → 3). Swiss government sites (kapo.tg.ch, sg.ch) did not load from curl or Chrome this session; Ben said to carry on and lean on Windy, so some rules come from search summaries and are marked.

| Spot | Verdict | Sources |
|---|---|---|
| Zugersee – Brüggli | **added, Pro** | Zug ordinance 753.5 and the [Schwyz navigation page](https://www.sz.ch/verwaltung/baudepartement/verkehrsamt/schifffahrt/wassersport.html/8756-8758-8802-9276-9293-12546-12560) (read in Chrome): the only start and landing place on Lake Zug is the Brüggli bathing area; 150 m rule from piers, baths, harbour entrances. Windy shows a kite marker at Zug. Pin `osm:w179045687` (Brüggli beach resort). No school or club found, hours and season unverified in the current text. Apple Maps agrees |
| Romanshorn | not added | Only the 2020 Thurgau notice found, no 2026 version. Stays out |
| Walensee (Walenstadt) | not added | St. Gallen says kiting allowed outside closed zones (search summary, page not read). [Kite Jungle](https://kitejungle.com/kite-places/switzerland/walenstadt-walensee): empty guide, average wind 2–3 kt, no school; no Windy marker on the lake. Unclear harbour rule |
| Lake Geneva | not added | Geneva navigation page (updated 30 Mar 2026): kites banned downstream of the Vengeron line. No Vaud commune corridor found |
| Zürichsee | not added | Zurich canton allows kiting outside closed zones, but the Windy markers (Zurich city, Rapperswil) sit in the banned lower lake or the banned St. Gallen/Obersee parts ([Schwyz page](https://www.sz.ch/verwaltung/baudepartement/verkehrsamt/schifffahrt/wassersport.html/8756-8758-8802-9276-9293-12546-12560)); no launch named. Open for a later pass |

**Windy (visitor):** the kite layer only partly loaded; markers seen at Zurich, Zug, Rapperswil. Nothing on Walensee. **Satellite:** not done.

**Reach by catalogue (not run in the app):** Zurich now reaches Zug (about 30 min), Isleten (1 h, closed in summer), Silvaplana (about 2.5 h); Lausanne and Geneva reach Yvonand and Portalban (1–1.5 h); Bern reaches both within 1 h; Basel only Zug and Isleten (1.5 h) among Swiss spots. Gaps: Geneva and Lausanne have no legal lake spot on Léman (Annecy and Bourget belong to the French cards); Zurich has no Zürichsee or Bodensee spot; Basel has nothing close (Germany/France cards).
