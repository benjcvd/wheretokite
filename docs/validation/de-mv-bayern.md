# Validation: Rügen, Mecklenburg Baltic and Bavarian lakes (zone `de-mv-bayern`, WHE-178)

Date: 2026-11-14. Method: [Windguru variant](../../tools/spots/validation/README.md#windguru-instead-of-windy-from-14-nov).
Past work: `DE.csv` had a famous-spots cut (2c1557a), Prerow added in WHE-91; `TO_CONFIRM.md` (NL/BE/DE) lists open pin questions.

Limits (said plainly): 16 spots, 11 web searches, so this is a **notes pass, not a full row-by-row recheck**. Pins stay on the OSM elements already in the CSV; not eyeballed on satellite. No official kite-zone text (Rostock, Zingst, Landratsamt Rosenheim, Zweckverband Brombachsee) was found for any spot, so no `banned` rule was added. Spot guides used: [visit-mv.com kite list](https://www.visit-mv.com/surf/kite/1) (regional tourism board, lists schools and spots), unplug, kite-and-windsurfing-guide, kiteforum.

## Our 16 spots

| Spot | Verdict | Sources and notes |
|---|---|---|
| Salzhaff – Pepelow | fixed (notes) | School on the campsite ([visit-mv](https://www.visit-mv.com/destinations/a-kitesurfing-school-pepelow), [VDWS](https://www.vdws.de/en/watersport-center/kitesurfschule-pepelow)); [unplug](https://www.unplug-kitesurf.com/spots/pepelow-germany): flat, SW–N, free access. |
| Warnemünde | fixed (notes) | [kiteforum](https://se.kiteforum.com/kitesurf/spot/warnemuende), [unplug](https://www.unplug-kitesurf.com/spots/warnemuende-germany): access 13. [ostsee.de](https://www.ostsee.de/warnemuende/strand.php) lists blocks 12–13 for wind and kite sports (and recommends 12). Summer swim zone with buoys. |
| Wustrow | ok | Baltic side waves, Bodden side flat; Wustrow Surf Center ([visit-mv](https://www.visit-mv.com/surf/kite/3)). Not re-read in detail. |
| Zingst | ok | [kitejungle](https://kitejungle.com/kite-places/germany/zingst): sports beach between piers 6 and 16, choppy; [off-to-mv](https://off-to-mv.com/destinations/a-surfspot-zingst). No official kite-zone text. |
| Rügen – Suhrendorf (Ummanz) | ok | [Surf Magazin](https://www.surf-magazin.de/en/spots-and-areas/baltic-sea/germany-s-largest-standing-area-ummanz-on-ruegen-the-up-and-coming-windsurfing-spot-of-the-month/): Germany's largest standing area, kite zone; one source says experts only because of land obstacles. DeafVentures school listed. |
| Rügen – Dranske | ok | Rügen Piraten school on the spot; W–NE winds (visit-mv, kite guide). Kreptitz (kite school, but kiting prohibited at the spot per one listing) not added. |
| Usedom – Karlshagen | ok | Surf and kite school at Zeltplatzstraße ([visit-mv](https://www.visit-mv.com/destinations/a-surf-and-kitesurf-school-usedom)). |
| Saal (Saaler Bodden) | fixed (notes) | Kitesportschule Simon on site, free access, SW/NW best ([visit-mv](https://www.visit-mv.com/surf/kite/3), [unplug](https://www.unplug-kitesurf.com/spots/saaler-bodden-born-germany)). |
| Rügen – Wiek | ok | Surf and kite camp, parking and rigging area ([kite guide](https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/wiek-ruegen-ruegen-germany.html)). E winds are gusty. |
| Gahlkow | fixed (notes) | [vorpommern.de](https://www.vorpommern.de/en/destinations/details/stamm/show/surfspot-galkow/), [kite guide](https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/gahlkow-usedom-greifswalder-bodden-germany.html): W–E, shallow 800 m, no school (nearest at Loissin). One-ish source for a school, Pro kept. |
| Usedom – Peenemünde | ok | Free access, few bathers, N–SE (visit-mv listing). One source only; Pro. |
| Usedom – Ückeritz | ok | Windsport Usedom school ([listing](https://www.werkenntdenbesten.de/e/53279991/segelschule/ueckeritz-usedom/windsport-usedom-segel-surf-und-kiteschule-bewertungen.html)), [kite guide](https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/ueckeritz-usedom-usedom-greifswalder-bodden-germany.html). |
| Prerow | ok | Kiteschule Darss ([visit-mv](https://www.visit-mv.com/destinations/a-kiteschool-darss)). Checked in WHE-91. |
| Chiemsee – Übersee (Feldwies) | ok | [Chiemgau tourism](https://chiemsee-chiemgau.info/en/kiting-amp-surfing) names the Feldwieser Bucht as the kite spot; [kiteforum](https://se.kiteforum.com/kitesurf/spot/chiemsee___feldwies): experts, ships. No official zone text found; "marked zone" wording stays from the earlier pass. |
| Chiemsee – Chieming | question | Nothing new found this time (the tourism page doesn't mention it). Kept Pro as before; KBC kite club source is from the old pass. |
| Brombachsee | ok | [VDWS Surf- und Kiteschule Brombachsee](https://vdws.de/en/watersport-center/brombachsee-surf-und-kiteschule) (May–October); [unplug](https://www.unplug-kitesurf.com/spots/brombachsee-allmannsdorf-germany): W wind, flat and chop. Landkreis boating rules ban surfing in protected zones; no kite-specific text. |

Build check (`spot-check` on `DE.csv`, 14 Nov): no PROBLEMS; all 51 DE spots agree with Apple Maps.

## Windguru, both ways (browsed as a visitor, 14 Nov)

Windguru has no kite tag on its Baltic map: every marker is a town forecast point (Prerow, Zingst, Saal, Usedom-Karlshagen, Rügen-Altefähr, Dranske, Wiek, Rambin...). Search for "Germany kite" returned only Holnis (Schleswig-Holstein, other zone). In Bavaria it has a flagged Chiemsee "Feldwieser Bucht" point and station.

- Kite-tagged Windguru markers in the zone: 1 (Feldwieser Bucht). Matched to ours: 1. Added: 0. Left out: 0.
- Town points that coincide with ours (not counted as kite markers): Prerow, Zingst, Saal, Karlshagen, Dranske, Wiek, Warnemünde area.
- Ours not on Windguru as a kite point: 15 of 16 (only Übersee/Feldwies).
- No gap line needed: Windguru shows fewer kite spots than we have.

| Windguru marker | Result |
|---|---|
| Chiemsee – Feldwieser Bucht | ours (Chiemsee – Übersee) |

Candidates seen in the guides but not added, no Windguru marker, so the unrated rule is not triggered: Born (Kitesurf & Kanu Born, Saaler Bodden, 6 km from Saal), Dierhagen (LOOP IN school, same water as Saal), Loissin (kitesafe school, 1 km from Gahlkow), Kreptitz (kiting prohibited), Boiensdorf (south Salzhaff, 12 km from Pepelow). Born and Boiensdorf are the ones to add if Ben wants more Baltic Pro spots.

## Windy, both ways (WHE-206, browsed as a visitor in Chrome, 15 Nov 2026)

Method: [step 2](../../tools/spots/validation/README.md#the-method-slowly-one-spot-at-a-time), Windy kite markers hovered one by one (name and stars read from the hover card; no scraping, no positions copied). Pins of the additions come from OSM beach ways (OSM API map boxes, since Overpass was down), checked against the school nodes mapped in OSM. Not seen on satellite.

- Windy kite markers in the zone: **47** (41 on the Baltic from Schwansee to Karlshagen, 6 in Bavaria; Timmendorfer Strand, Priwall, Bodensee and Austria belong to other zones).
- Matched to ours: **12** (Pepelow, Warnemünde, Zingst, Prerow, Saal, Suhrendorf, Dranske, Wiek, Gahlkow, Karlshagen, Chiemsee, Brombachsee).
- Added as Pro: **8**. Left out: **27**.
- Ours not on Windy as a marker: Wustrow, Usedom – Peenemünde, Usedom – Ückeritz, Chiemsee – Chieming (4 of 16).
- Our spots before → after: 16 → 24 (1 free, 23 Pro, 0 archived; before 1 free, 15 Pro).

| Windy marker (stars) | Result |
|---|---|
| Pepelow 5, Warnemünde 5, Zingst 5, Prerow 3, Saal 5, Suhrendorf 5 (Ummanz), Dranske 5, Wiek 5, Gahlkow 4, Karlshagen 4, Chiemsee 5, Brombachsee 5 | ours |
| Schaprode 4 | **added (Pro)**: visit-mv spot page, beach `w40089864` |
| Thiessow 5 | **added (Pro)**: ProBoarding school ([visit-mv](https://www.visit-mv.com/surf/kite/2), checkyeti), Weststrand `w25681717` |
| Lubmin 5 | **added (Pro)**: [visit-mv Surfspot Lubmin](https://www.visit-mv.com/destinations/a-surfspot-lubmin), Ostsee Kiteschule mapped in OSM, beach `w1423866550` |
| Born 5 | **added (Pro)**: Kitesurf & Kanu Born ([visit-mv](https://www.visit-mv.com/destinations/a-kitesurf-kanu-born), [VDWS](https://www.vdws.de/en/watersport-center/kitesurf-und-kanu-born)), beach `w712040162` |
| Juliusruh 3 | **added (Pro)**: visit-mv Schaabe/Juliusruh, Kitesurf-Factory school in OSM, beach `w930073360` |
| Kühlungsborn 5 | **added (Pro)**: visit-mv kite spot page, beach `w1206551977` |
| Kägsdorf 3 | **added (Pro)**: visit-mv Kägsdorf (SW wind, car park), beach `w244094195` |
| Ammersee 5 | **added (Pro)**: [unplug Mühlfeld](https://www.unplug-kitesurf.com/spots/ammersee-muehlfeld-germany), beach `w71890612` |
| Dierhagen 3 | left out: LOOP IN school works on the Saaler Bodden, but no OSM element on the Bodden shore (the Dierhagen beaches in OSM face the Baltic); same water as Saal and Born, 5 km. Second pass |
| Starnberger See 5 | left out: kite guides name Ambach and Tutzing (W–NW, autumn only), but OSM has only bathing beaches and no kite zone: no pin yet. Second pass |
| Rosengarten 4, Pritzwald 1 | left out: both on the visit-mv kite list, but no OSM beach found for either village (Overpass down). Second pass |
| Rerik 4 | left out: Oceanblue school on site, but the guide says mainly off season and the only OSM beach is a nudist area on the Salzhaff: no pin |
| Hiddensee 5 | left out: boat-only, inside the national park, and no source says kiting is allowed there |
| Kreptitz 3 | left out: kiting prohibited per an earlier listing (see Dranske note) |
| Altmühlsee 5 | left out: sources are windsurf only (Schlungenhof), no kite source |
| Lechstaufe 5 | left out: no kite source found at all |
| Ahrenshoop 4, Prora 2, Baabe 3, Gager 3, Altefähr 3, Neuhof (Poel) 3, Schwansee 3, Nordstrand 2, Grabow 2, Pruchten 2, Usedom 3, Ahlbeck 3, Ludwigsburg 2, Wohlenberger Wiek 2, Markgrafenheide 2, Polchow 1, Rappin 1, Neu Reddevitz 1 | left out: only an aggregator list or nothing names them as kite spots, no local source (the kite-and-windsurfing-guide lists Baabe, Altefähr, Prora, Grabow, Nordstrand, Polchow, Neu Reddewitz and Markgrafenheide without details). Candidates for a second pass; Markgrafenheide sits in a protected heath |

Gap line: Windy shows 47 markers against our 24 rows after this pass. Most of the 27 left out are 1 to 3 star village markers that no school, club or town page names as a kite spot, or have no OSM beach at the place; they are listed above so a second pass can pick them up when Overpass is back.

Build check (`build_spots.py` on `DE.csv`, 15 Nov): exit 0, no PROBLEMS, Apple Maps agrees on 61 rows. One `uncertain` among ours: Rügen – Schaprode (OSM beach faces N 9°, Apple water at 320°, 49° apart): the pin is the ferry-port beach on a sheltered Bodden inlet, so the exact facing is loose; the spot is flat-water whichever way it faces. Second look worth a satellite check.

## Recheck on 21 Nov 2026 (WHE-251)

The card asked for a Windy comparison "because only Windguru was done". It was already done: the Windy pass above (WHE-206, 15 Nov) is merged. Nothing was redone.
- State of the zone's 24 rows now: 8 free, 8 Pro, 8 archived (WHE-214, 16 Nov, archived 8 doubtful rows: Wiek, Gahlkow, Peenemünde, Ückeritz, Brombachsee, Chieming, Kägsdorf, Ammersee). The archived rows are kept and easy to revive.
- The left-out Windy markers (27) stand as written above. Overpass was still down on 21 Nov (all endpoints refused or timed out), so the "second pass" candidates that need a new OSM pin (Dierhagen, Starnberger See, Rosengarten, Pritzwald, Rerik) can't be pinned yet. Nominatim finds only a village and a car park for Dierhagen Strand, not a Bodden beach.
- Nothing changed in the CSV, so no new `spot-check` was needed.
