# Validation: Austrian, Swiss, Hungarian and Czech lakes (zone `central-lakes`, WHE-199)

Date: 2026-11-21. Method: [validation method](../../tools/spots/validation/README.md#windguru-instead-of-windy-from-14-nov) (Windguru instead of Windy).
Zone = the 7 rows of `AT.csv`, `CH.csv`, `CZ.csv`, `HU.csv` (Burgenland, Graubünden, Uri, Vaud, Jihomoravský, Somogy).
Counts: 7 → 8 rows. Free 6 → 2 (Podersdorf, Silvaplana), Pro 1 → 3 (Breitenbrunn, Neusiedl am See, Isleten), archived 0 → 3 (Flüelen, Yvonand, Siófok). Spots added: 1 (Isleten, replaces Flüelen).
Past work: `git log` shows only the Oct catalogue passes; `TO_CONFIRM.md` had five open questions for this zone, now settled below.

Limits of this pass (said plainly): about 20 web searches, Chrome for Windguru and the Uri regulation PDF. Pins are unchanged OSM elements,
not re-checked on satellite. Overpass was down during the pass, so the new Isleten pin is the OSM parking element of the Seegarten Isleten restaurant
(the official info board names that car park as the launch access), not a beach or kite feature. The sector column stays empty (build computes it).

| Spot | Verdict | Sources | Rules and notes |
|---|---|---|---|
| Podersdorf am See | fixed (notes) | [Kiteforum, Nordstrand](https://se.kiteforum.com/kitesurf/spot/Neusiedler_See___Podersdorf_Nord_Nordstrand) (official kite beach, fee); [Kiteriders school](https://www.checkyeti.com/de/p/1559/kiteriders) at Nordstrand 1; [Burgenland tourism](https://www.burgenland.info/en/experience/sporty-and-active/in-the-water/water-sports/kitesurfing) (1.5 m average depth); Windguru flag marker "Podersdorf Nord-Nord Strand, kitesurfing.at" | Kiteforum: no kiting within 200 m of the shore lake-wide 10 May to 20 Sep outside the kite zone. Not an official text, so no `banned`. "Also Breitenbrunn" line removed (own row) |
| Neusiedl am See | fixed, tier → Pro (Apple Maps check "uncertain": 38° apart on a reed-edged bay, unchanged) | [Surf magazine spot guide 2017](https://www.surf-magazin.de/en/spots-and-areas/lakes/spot-guide-austria-lake-neusiedl-and-lake-zicksee-these-are-the-best-windsurfing-spots/) (northernmost bay, reeds, southerly winds; editor says parts are outdated); [Seebad listing](https://www.burgenland.info/en/dc/detail/POI/salty-lake-sup-kajak-wing) rents SUP and wing, no kite | The old note claimed a "kite zone by the Seebad": no source found, removed. No school here. Weak evidence, so Pro, not dropped. TO_CONFIRM |
| Breitenbrunn (Pro) | ok (notes) | [West Coast Kiters](https://burgenland.info/en/dc/detail/POI/kite-school-west-coast-kiters-1) school beside the campsite; [Unplug](https://www.unplug-kitesurf.com/spots/neusiedler-see-breitenbrunn-austria) (SE and NW, riding zones, small launch) | Two sources: stays Pro |
| Silvaplana | fixed (notes) | [Engadin tourism](https://engadin.ch/en/kitesurfing); [Swiss Kitesurf school](https://kitesailing.ch/en/spot/spotinfo-kitesurfing); [Kiteforum](https://se.kiteforum.com/kitesurf/spot/silvaplana_see); [MySwitzerland](https://www.myswitzerland.com/en/experiences/lake-silvaplana-a-kitesurfing-gem/); Windguru spot "Lake Silvaplana" | Zone plan, marked launch points, 30 m shore strip, membership with IKO/VDWS card and insurance (2021 [school flyer](https://silvaplana.ch/docs/2021---wassersportflyer_web.pdf), may have changed). Rules in notes, not `banned` (no dated season) |
| Urnersee – Flüelen | **archived** | Uri boating regulation [50.2115](https://www.lexfind.ch/tol/17589/de) (art. 1 and 2, art. 3 para 1a/1b, read in Chrome) | Strandbad Flüelen and Gruonbachstrand Flüelen are listed ban zones, and "the only kite launch on the lake is the delta north of the Isenthaler stream at Isleten". Our pin sat in a ban zone: wrong place |
| Urnersee – Isleten (new, Pro) | added | Same regulation (art. 3 para 1b: no launching 15 Jun to 31 Aug); [Canton Uri info board, Feb 2016](https://ur.ch/_doc/327242) (experienced riders only, N and S wind with thermals, steamer and 150/200 m rules); [Kitejungle](https://kitejungle.com/kite-places/switzerland/isleten-urnersee) (club or day members since 2021); Windguru flag marker "Isleten Bachdelta" | `banned` `06-15..08-31` from the cantonal regulation. Pin: OSM car park of the Seegarten Isleten (see limits). Foehn warning in notes |
| Lac de Neuchâtel – Yvonand | **archived** | [Kiteforum Neuchâtel pages](https://se.kiteforum.com/kitesurf/spot/lac_de_neuchatel___la_plage) (summer kiting "authorized" but the page is not clearly Yvonand); [Vaud navigation restrictions](https://www.vd.ch/environnement/eaux/utilisation-des-eaux/restrictions-pour-la-navigation-interieure) (south shore reserve: 50 m shore strip closed, summer-only zone); no school, no club | No source says kiting is allowed at Plage des Pins. Worst case rule: archived. Windguru has only a generic "Lac de Neuchâtel" forecast, no kite flag |
| Nové Mlýny (Pasohlávky) | fixed (notes) | [Kudy z nudy](https://www.kudyznudy.cz/aktivity/windsurfing-na-palave) and [Mikulov tourism](https://www.mikulov.cz/en/tourist/cycling/22/pasohlavky-around-the-upper-musov-and-middle-vestonice-reservoirs-of-nove-mlyny-hydraulic-structure) list kite surfing on the reservoirs; [Kemp Yacht Club Dyje](https://czechcamping.com/892) advertises kite and windsurf conditions (season 1 Apr to 31 Oct) | Pasohlávky side is the upper reservoir with the big campsite, which answers the TO_CONFIRM pin question as far as it can be. No kite school, no official zone. Kept free: kiting is named by two tourism pages |
| Balaton – Siófok | **archived** | Kiteforum lists a school at Sóstó, but a [windsurf guide](https://windsurf.co.uk/featured/hungary-lake-balaton/4) says kiting is prohibited at the Siófok launch; [Ezüstpart beach page](https://szallas.hu/programok/ezustpart-szabadstrand-siofok-p4084) never mentions kiting | The only Hungarian row. No source confirms the Ezüstpart pin, so by the worst-case rule it is archived (kept, easy to revive). Another Balaton launch with a school could replace it |

## Windguru, both ways (browsed as a visitor, 21 Nov, map and spot search by name)

Windguru shows forecast points, not kite ratings. I searched each of our spot names plus "Podersdorf", "Urnersee", "Siófok", "Balaton", "Pasohlávky", "Breitenbrunn", "Neusiedl am See" and "kite".
Markers named or flagged as a kite or surf club in the zone: 4. Matched to ours: 2 (Podersdorf; Isleten after the fix). Added: 1 (Isleten, but it replaces Flüelen). Left out: 2.
Plain forecast points with no flag (Lake Silvaplana, Lac de Neuchâtel, Urnersee, Sisikon, Zicksee, Fertőrákos, Mörbisch) count as "ours or not kite". Not a full map sweep of Balaton: only Siófok and the name search.

| Windguru marker | Ours |
|---|---|
| Podersdorf Nord-Nord Strand, kitesurfing.at (flag) | Podersdorf am See |
| Urnersee Isleten, Isleten Bachdelta (flag) | Urnersee – Isleten (added, replaces Flüelen) |
| Urnersee Grounbach, Surfclub-Uri (flag) | left out: Gruonbachstrand is a ban zone in the Uri regulation |
| Urnersee Bootshafen Flüelen (flag) | left out: a harbour, kiting banned there |
| Segelsportclub Podersdorf (flag) | left out: a sailing club, not a kite beach |
| Siófok, Siófok kikötő, Siófok platform (flag, station) | left out: harbour and platform stations, not kite spots |

Gap line: Windguru shows no more kite spots than we have; the zone's real gap is the opposite, the sources for Yvonand, Siófok and Neusiedl are thin.
Our spots not on Windguru as kite markers: Breitenbrunn, Neusiedl am See, Silvaplana, Yvonand, Nové Mlýny, Siófok (all only plain forecast points or nothing).
