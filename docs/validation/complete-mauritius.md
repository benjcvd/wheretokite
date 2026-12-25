# Complete review: Mauritius and Rodrigues (WHE-592, 24 Dec 2026)

**Where I stopped:** finished. Every live spot was looked at on satellite, and Windy was compared both ways.

Live spots 7 → 15 (1 free, 14 Pro), plus 2 archived rows. That is 8 more spots, about 136 more forecast calls a day.
Build: no PROBLEMS, Apple Maps agrees on 15 of 15. This replaces the verdicts in [mu.md](mu.md).

## Faults fixed, by risk to riders

1. **Palmar was on the wrong bay.** The pin faced north-east (35°), so the usual south-east wind was judged almost offshore. It is now on Palmar public beach, facing ENE (66°): south-east is side-shore to onshore.
2. **Anse Mourouk (Rodrigues) was on a river inlet** behind the beach, and so was its blue area. Both are now on the lagoon, by the Osmosis school.
3. **Le Morne was about 200 m north of the kite beach**, with no warning that east to north wind is gusty (it comes over the mountain). Pin moved, warning added.
4. **Poste Lafayette was on a hamlet shore**, not on the public beach riders use. Moved.
5. **Warnings were missing** on currents, tide and launches. Every live spot now has 1 to 3 sourced "Before you go" lines.

## Every live spot

Pin and blue area: seen on Esri satellite imagery with `shore` and `waterSectorDeg` drawn from this ticket's build, 24 Dec.
Duplicates: none. Reachable: `ferry` is the normal state for an island country (WHE-580); on-island searches return the spots.

| Spot | Tier | Pin (OSM) | Faces | Blue area | Verdict |
|---|---|---|---|---|---|
| Le Morne Lagoon | free | n10875482985 | 112° | lagoon shore, right | fixed: pin, gust warning |
| Bel Ombre | Pro | w401216742 | 175° | lagoon shore, right | ok; current, gust and tide lines |
| Riambel | Pro | w409080111 | 173° | lagoon shore, right | new; high tide only |
| La Preneuse (Martello Tower) | Pro | w116709092 | 271° | both sides of the sand point | new; needs N to NW wind |
| Mon Choisy | Pro | w205779416 | 277° | the whole bay, right | brought back: works in N to W wind |
| Cap Malheureux | Pro | n10148102726 | 20° | beach and small cove, right | new |
| Anse la Raie | Pro | n5623646901 | 62° | the bay, right | ok; launch and coral lines |
| Grand Gaube | Pro | w1109105206 | 13° | village bay, right | new |
| Melville | Pro | w1109144943 | 87° | jagged small points, right water | new |
| Roches Noires | Pro | w1109144996 | 35° | jagged small coves, right water | new; experienced riders only |
| Poste Lafayette | Pro | n7001019768 | 117° | the crescent, plus the rocky point at its north end | fixed: pin |
| Palmar / Belle Mare | Pro | n10148601338 | 66° | right | fixed: pin and orientation |
| Pointe Jérôme | Pro | w421673596 | 44° | wraps the hotel peninsula, including the inlet behind it | new; see For the Lead |
| Pointe d'Esny | Pro | w417388538 | 94° | right | ok; current and marine park lines |
| Anse Mourouk | Pro | n6108966813 | 188° | right | fixed: pin and blue area |

### Winds: what the app accepts

on = onshore or side-onshore, side = side-shore, adv = side-offshore (advanced riders only), – = scores 0.

| Spot | N | NE | E | SE | S | SW | W | NW | Against guides |
|---|---|---|---|---|---|---|---|---|---|
| Le Morne | adv | side | on | on | side | adv | – | – | SE right; E to N gusty, said in the warning |
| Bel Ombre | – | – | – | on | on | on | side | – | guide says from ENE; ours is stricter (due E meets open sea) |
| Riambel | – | – | side | on | on | on | side | – | SE to S, right |
| La Preneuse | side | – | – | – | adv | on | on | on | N to NW, right |
| Mon Choisy | side | – | – | – | adv | on | on | on | N to W, right |
| Cap Malheureux | on | on | side | adv | – | – | adv | side | SE slightly offshore, right |
| Anse la Raie | side | on | on | side | adv | – | – | adv | NE to SE, right |
| Grand Gaube | on | on | side | – | – | – | adv | on | guides also ride SE; ours scores it 0 (122° off the bay launch) |
| Melville | side | on | on | on | side | – | – | – | E and NE, right |
| Roches Noires | on | on | on | adv | – | – | – | side | E to NE, right |
| Poste Lafayette | adv | side | on | on | side | adv | – | – | NE to S, right |
| Palmar | side | on | on | side | adv | – | – | adv | SE, right |
| Pointe Jérôme | on | on | on | side | – | – | – | side | E to SE, right |
| Pointe d'Esny | side | on | on | on | side | – | – | – | N to SSE, right |
| Anse Mourouk | – | – | side | on | on | on | side | – | SE trade, right |

La Preneuse and Mon Choisy use `sector` 160: no source has riders there in a southerly, so it is not offered as side-shore.

## Windy, both ways

As a visitor in Chrome, 24 Dec, zoomed in along the whole coast. The 23 Dec pass counted 15 markers because the others only appear when zoomed in.

**23 markers** (21 Mauritius, 2 Rodrigues): 7 already ours, 8 added, 2 added as archived, 6 left out. Every live spot of ours is on Windy.

| Windy marker (stars) | Result |
|---|---|
| Le Morne Kitebeach (5), Bel Ombre (4), Anse la Raie (5), Pointe d'Esny (4), Poste Lafayette (3), La Palmerie (3, our Palmar), La Passe Sud Est (3, our Anse Mourouk) | already ours |
| Cap Malheureux (5), Mon Choisy (4), Grand Gaube (3), Roches Noires (3), Pointe Jérôme (3), Martello Tower (3), Riambel (1), Melville (1) | added, Pro |
| Baie du Cap (1) | archived: strong pass currents, sharks, experts with a boat |
| Cemetery (1) | archived: shallow reef wave, side-offshore, stony launch, experts only |
| One Eye (5), Chameau (5), Little Reef (5), Manawa (3) | left out: outer-reef waves ridden from the Le Morne launch or La Pointe; described in Le Morne's notes |
| Isle aux Cerfs (1) | left out: boat only |
| "Rodrigues Island" (1) | left out: no named place, no source |

**Gap:** no real one left. What we leave out is expert waves off Le Morne, one boat-only islet and one unnamed marker.

## Beyond Windy, looked at and left out

- **La Prairie** (beside Le Morne): named by two guides, but the beach faces west, so the trade wind is offshore there.
- **Blue Bay:** marine park with permits, boats and a narrow beach.
- **Flic en Flac:** sources disagree; offshore in the trade wind, experts only.
- **Bain Boeuf** (1.3 km from Cap Malheureux), **Telfair** (Bel Ombre), **Coco Beach** (Belle Mare): the same water as a spot we have.
- **Trou d'Eau Douce, Gris Gris, Ilot Sancho, Île aux Bénitiers:** rocks, or boat only.
- **Rodrigues, Graviers, Saint-François, Île aux Chats:** guided trips and downwinders from Mourouk.

**By wind:** SE trade: south, south-west and east coasts, and Rodrigues. E to NE: Pointe d'Esny, Palmar, Melville, Anse la Raie, Cap Malheureux. N to NW (summer): La Preneuse, Mon Choisy.

## Rules

- **No kite zone and no permit for individual riders**: Tourism Minister Richard Duval, [L'Express, 31 Jul 2025](https://fr.allafrica.com/stories/202507310462.html). So nothing is in `banned`.
- **Not read:** the Tourism Authority (Kite Surfing) Regulations 2015 exist, but I found no text. A [forum thread](https://kiteforum.com/viewtopic.php?t=2396203) reports a 2016–17 plan to limit kiting to a few places; the 2025 answer contradicts it.
- **Dolphins and whales:** kite surfing is banned within 500 m of the closest one ([GN 154 of 2012, reg. 10](https://faolex.fao.org/docs/pdf/mat116851.pdf)). In La Preneuse's warnings.
- **Blue Bay Marine Park:** a recreational permit is needed in its zones ([GN 196 of 2007](https://faolex.fao.org/docs/pdf/mat82561.pdf)). Its northern limit, Pointe Corps de Garde, is about 2 km south of the Pointe d'Esny pin. Its full zone text (GN 172 of 2001) could not be opened.
- **Rodrigues:** the marine reserves (GN 2 of 2007) are Rivière Banane, English Bay, Grand Bassin and Passe Demie, none at Mourouk. No kite rule found for SEMPA, the south-east protected area.

## Sources

- [Kite in Moris](https://kiteinmoris.com): pages on Le Morne, Bel Ombre, Palmar, Poste Lafayette, La Pointe d'Esny, Anse la Raie, Baie du Cap, Rivière des Galets, La Prairie, Blue Bay, rules, tides, Rodrigues and schools (2026).
- [Kiteforum spot guide](https://se.kiteforum.com): Grand Gaube, Martello Tower, Roches Noires, Melville, Riambel, Mon Choisy, Cap Malheureux, Pointe Jérôme, Cemetery, La Passe Sud Est.
- [Mauritius Surf Holidays](https://mauritiussurfholidays.com/en/kitesurf/spots.html), [Kitetrip Planner, Cap Malheureux](https://kitetrip-planner.com/en/kitesurfing-cap-malheureux/), [Let's Kite, Pointe Jérôme](https://lets-kite.com/en/spots/18960/kitesurf/pointe-jerome), kiteloopers.com (Melville), unplug-kitesurf.com, spots.universkite.fr (Mourouk).
- Schools named by these pages: East Kite School (Palmar), Kite at North (Grand Gaube), Specialised Kiteboarding (Pointe Jérôme), Osmosis (Mourouk).

## Worth your look, Ben

1. **Palmar**: is the public beach where you'd launch?
2. **Anse Mourouk**: pin and blue area now on the lagoon.
3. **Grand Gaube**: the app says no in south-east wind, though guides ride it. I kept the safe side.
4. **La Preneuse**: our only Black River spot, for north to north-west wind.
5. **Roches Noires**: rocky, hard launch. Kept as Pro with a warning.

## For the Lead

- **Flat lagoons typed as sea:** Anse Mourouk, Poste Lafayette and La Preneuse are lagoons, but typed `lagoon` the build snaps them to the wrong shore. As `sea` they are scored with ocean waves, so "flat water" riders see them marked down. Suggested fix: let a lagoon take its orientation from the coastline.
- **Pointe Jérôme's blue area** wraps the hotel peninsula into the inlet behind it. The wind check is unaffected.
- **Single-side hints** in the form `DIR:label:bay` break the build.
