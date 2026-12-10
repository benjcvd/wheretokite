# Validation: Baltic states and Finland (zone `baltic-finland`, WHE-198)

Date: 2026-11-21. Method: [validation method](../../tools/spots/validation/README.md#windguru-instead-of-windy-from-14-nov) (Windguru instead of Windy).
Zone = `LV.csv`, `LT.csv`, `EE.csv`, `FI.csv`. Build: `spot-check` on all four, no PROBLEMS; Apple Maps agrees on every non-archived row.
Counts: 14 → 17 rows. Free 10 → 9, Pro 3 → 2, archived 1 → 6.
Past work: `FI.csv` said "not web-verified"; the others had only the October catalogue pass. No `TO_CONFIRM` entry for these countries.

Limits, said plainly: about 12 web searches and a few page reads. Pins are OSM elements, not re-checked on satellite.
Official kite text exists for none of them, so **no `banned` is encoded**. Rule of 2 Nov applied: no kite source found = archived, not asked.
Chrome was used for Windguru only. Sector columns stay empty, as before.

| Spot | Verdict | Sources | Rules and notes |
|---|---|---|---|
| Rīga – Vecāķi (new, free, replaces Vakarbuļļi) | added | [Riga city guide](https://www.liveriga.com/en/8949-vecaki) (kite-board on windy days); [Windy.app spot page](https://windy.app/forecast2/spot/82497/Vecaki+Latvia+Vecāķi/statistics) (N, NE, NW, spring and autumn) | Pin `osm:w1037955484` (Vecāķu pludmale). Summer bathing rules not read: in notes |
| Rīga – Vakarbuļļi | archived | City guides ([In Your Pocket](https://inyourpocket.com/riga/vakarbulli-beach_136085v), liveriga) call it a Blue Flag bathing beach; no kite page names it | The old note "Riga's main kite beach" had no source. Windguru has a kite point at neighbouring Daugavgrīva, but no local text |
| Jūrmala – Bulduri (was Pro) | archived | No kite source found | Same reason |
| Liepāja | ok | [Kiteforum](https://se.kiteforum.com/kitesurf/spot/liepaja); Windguru "Liepāja, DR pludmale (Kites.lv)" (flag) | Open Baltic beach, waves in W |
| Ventspils | ok | [Kiteforum](https://se.kiteforum.com/kitesurf/spot/Ventspils4c); [Visit Ventspils](https://visitventspils.com/en/?p=83843) (beach south of the harbour for wind sports) | |
| Pāvilosta (new, Pro) | added | [Unplug](https://www.unplug-kitesurf.com/spots/pavilosta-latvia) (intermediate, chop and waves, May–Sep); [South Kurzeme tourism](https://dienvidkurzeme.travel/what-to-see-and-do/item/322554/sightseeing/2916374) (kiters in storms, piers); Windguru "Pavilosta, Piekraste.com" (flag) | Pin `osm:w157860142`, about 400 m from the town centre. No kite school confirmed, so Pro |
| Svencelė (Curonian Lagoon) | ok | [Lithuania travel](https://lithuania.travel/en/where-to-visit/undiscovered-gems/svencele); IKO guide (schools KNoTS, Windigo); Windguru "Svencele, Windigo – Svencele Kite Spot" | Flat lagoon, learning spot |
| Klaipėda – Melnragė | archived | Guides describe a surf beach, no kite source | |
| Šventoji (was Pro) | archived | Only a surf and kite school mention in search, unconfirmed | |
| Pärnu | ok | [Visit Estonia](https://visitestonia.com/en/kitesurfing-and-wing-foiling-lessons-at-parnu-beach) (school on the beach, Apr–Nov); [Kitejungle](https://kitejungle.com/kite-places/estonia/parnu); Windguru "Pärnu beach, Pärnu Surf Zone" | |
| Tallinn – Pirita | ok (not re-sourced) | Windguru flag "Pirita"; Windfinder lists it | Kept; summer swimmers note stays |
| Tallinn – Kakumäe (Pro) | ok | Windguru "Kakumäe Surfiklubi" (flag) | A surf club is on site |
| Yyteri (Pori) | ok | [Kiteforum](https://se.kiteforum.com/kitesurf/spot/yyteri_lahti) (school, rescue, parking); [Yle](https://yle.fi/a/74-20171120) (boarders' favourite, safe, few rocks); [Wannakitesurf](https://wannakitesurf.com/spot/Europe/Finland/Yteri) | |
| Kalajoki – Hiekkasärkät | fixed (pin, notes) | [Rautio Surf Center](https://ray-nectarine-4lss.squarespace.com/yhteiso/rautio-sports-surf-center) (third-party mirror: kite courses and rental at the campsite); IKO lists Kalajoki | Pin changed from a text query to `osm:r309519` (same beach) |
| Oulu – Nallikari | ok (notes) | Local paper Kaleva galleries of kiters at Nallikari; [Windy.app](https://windy.app/pt/forecast2/spot/262284/Nallikari%2C+Oulu/statistics) kite forecast | One local source, text not read. Kept free |
| Helsinki – Aurinkolahti | archived (unchanged) | | |
| Hanko – Tulliniemi (new, archived) | archived | [Visit Hanko](https://visithanko.fi/en/teemasivu/hanko-offers-top-conditions-for-kitesurfing/) (almost all winds, shallow sand; names Tuuliniemi, Silversand, Tulliniemi); Windguru "Hanko Tulliniemi" (flag) | `# archived: unrated on Windguru`. Only fitting OSM beach is the harbour-side bathing beach (faces SE) and the build marks it as needing a ferry, which looks wrong for Hanko. Revive once a better pin exists |

## Windguru, both ways (browsed as a visitor, 21 Nov, spot search by country name)

Windguru's search lists forecast points, not kite ratings. I counted points carrying the school/club flag that are not harbours or stations:
about 15 in the four countries. Matched to ours: 6 (Liepāja, Svencelė, Pärnu, Pirita, Kakumäe, Daugavgrīva ≈ our archived Vakarbuļļi). Added: 1 Pro (Pāvilosta) + 1 archived (Hanko). Left out: 7.

| Windguru marker | Ours |
|---|---|
| Kintai, Kintu kaitu klubas (flag) | left out: kite club on site since 2009 (IKO), but no OSM beach on the lagoon shore fits, so it can't be pinned |
| Dreverna (Lithuania, no flag) | left out: named in an IKO guide only, no local source, no OSM element |
| Ragaciems, Kolka (Latvia, flags) | left out: no local kite source found |
| Gauja / Carnikava, Allaži, Burtnieki, Viboni, Salacgrīva (Latvia, flags) | left out: lakes, river or harbour points with no kite source |
| Laulasmaa Surfikool (Estonia) | left out: windsurf school, no kite source |
| Lauttasaari, Larukite (Helsinki) | left out: Helsinki city shore, only a shop page (varuste.net) names it |

Gap line: Windguru shows roughly as many flagged points as we have spots; the extras are mostly harbours, lake points and windsurf schools, so nothing material is missing that I could source. Kintai and Latvia's Gulf of Riga coast (Saulkrasti, Ragaciems, Carnikava) deserve a local-language pass later.
