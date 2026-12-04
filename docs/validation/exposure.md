# Downwind sea, upwind land: second pass (WHE-266)

Your rule (3 Dec): a wind is **dangerous** when there is open sea downwind (you drift out), and only **gusty** when it comes over land. Measured per wind direction, every 5°, from the water in front of each pin. Downwind: no land within 2 km. Upwind: land within 300 m. Compared with today's rule for a straight beach (100°+ off the beach direction scores 0). Only clear cases are listed: stricter = a wind at most 85° off the beach with no land within 2 km downwind; cross-cove = a wind 115–150° off the beach with land within 1 km downwind over a run of 20° or more (a wind more than 150° off is straight offshore and is never called safe).

## Lead's read (3 Dec)

- **Your rule fits the data better than the cove sectors did.** 536 of 676 sea spots behave exactly like today's straight beach. The sectors pass would have wrongly zeroed the cross-cove winds at 89 coves; this pass treats them as safe but gusty.
- **Stricter (58 spots): the safety gain.** These are winds rideable today but with open sea behind you: estuaries and spits such as Ouistreham, Cuxhaven, Hoylake, Mesquer and Châtelaillon. Runs of 15° or more look real. Single 5° hits (e.g. Beauduc 330°) are probably the ray grazing a jetty.
- **Cross-cove (92 spots): the gain on good days.** In these, winds that score 0 today would push you onto land, coming over a headland: Cala Tirant, La Fosca, El Médano, Pointe Rouge. A few look doubtful and need a look by eye: Les Hemmes de Marck is a straight beach, and the Calais harbour walls probably fake it.
- **Leucate area:** no Leucate spot shows up in either list, so the odd look of La Palme and Parc des Dosses comes from their direction, not from this measure (WHE-298 is checking it).
- **Proposed next step (scoring change, needs your OK):** store both lists per spot in the catalogue. In the engine, a "stricter" wind scores 0, and a cross-cove wind gets a gust penalty instead of 0 (start at −30 %, your call). Product builds it, tested on Cala Tirant and Ouistreham, and you review before it ships.

## Summary

- **676 sea spots measured**, 0 skipped (no shore near the pin).
- **536 agree with today's rule** on every direction.
- **58 would get stricter**: some wind today rideable has open sea downwind.
- **92 have winds today scored 0 that blow onto land**: cross-cove winds, safe but gusty.

## Stricter: rideable today, but open sea downwind

| Spot | Beach faces | Winds (from) |
|---|---|---|
| Nafplio (Karathona) (`gr-nafplio-karathona`) | 97° | 15–80°, 115–150° |
| Drepano (Rio – Patras) (`gr-drepano-rio-patras`) | 27° | 40–110° |
| Fehmarn – Orth (Orther Bucht) (`de-fehmarn-orth-orther-bucht`) | 323° | 340–45° |
| Hoylake – Red Rocks (`gb-hoylake-red-rocks`) | 358° | 355–0°, 10–55°, 75–80° |
| Narin – Portnoo (`ie-narin-portnoo`) | 282° | 200–250° |
| Cuxhaven – Kugelbake (`de-cuxhaven-kugelbake`) | 47° | 100–130°, 325–335° |
| Ouistreham – Riva-Bella (`fr-ouistreham-riva-bella`) | 41° | 90–125°, 325° |
| Mesquer – Sorlock (`fr-mesquer-sorlock`) | 305° | 265–290° |
| Bantham (`gb-bantham`) | 292° | 350–15° |
| Oulu – Nallikari (`fi-oulu-nallikari`) | 244° | 160–180° |
| Châtelaillon-Plage (`fr-chatelaillon-plage`) | 278° | 340–0° |
| Bol (Brač) (`hr-bol-brac`) | 178° | 95–110°, 260° |
| Breskens – Oost (`nl-breskens-oost`) | 5° | 280–300° |
| Calshot (`gb-calshot`) | 123° | 40–45°, 145–150° |
| Fleetwood – Marine Beach (`gb-fleetwood-marine-beach`) | 11° | 80–95° |
| Baarland (`nl-baarland`) | 158° | 75–80°, 235–240° |
| Pervolia (Faros) (`cy-pervolia-faros`) | 96° | 15–25° |
| Wremen (`de-wremen`) | 266° | 340–350° |
| Langeoog – Nordstrand (`de-langeoog-nordstrand`) | 312° | 30–35°, 230° |
| Mar Menor – Los Narejos (`es-mar-menor-los-narejos`) | 169° | 240–250° |
| Pounta (`gr-pounta`) | 312° | 25–35° |
| Capo Peloro (Torre Faro) (`it-capo-peloro-torre-faro`) | 80° | 355–0°, 160° |
| Terschelling – Groene Strand (`nl-terschelling-groene-strand`) | 174° | 245–255° |
| Neuharlingersiel (`de-neuharlingersiel`) | 349° | 265–270° |
| Dorum-Neufeld (`de-dorum-neufeld`) | 304° | 20–25° |
| Fehmarn – Wulfener Hals (`de-fehmarn-wulfener-hals`) | 136° | 55°, 215° |
| Sylt – List (Königshafen) (`de-sylt-list-konigshafen`) | 40° | 120–125° |
| Port-Camargue – Plage Sud (`fr-port-camargue-plage-sud`) | 270° | 185–190° |
| Fromentine (`fr-fromentine`) | 268° | 345–350° |
| Wallasey (New Brighton) (`gb-wallasey-new-brighton`) | 290° | 205–210° |
| Tiree – Gott Bay (`gb-tiree-gott-bay`) | 108° | 25–30° |
| Vouliagmeni (`gr-vouliagmeni`) | 92° | 10–15° |
| Tramore (`ie-tramore`) | 225° | 300–305° |
| Grado – Pineta (`it-grado-pineta`) | 182° | 260–265° |
| Westkapelle (`nl-westkapelle`) | 236° | 315–320° |
| Dornumersiel (`de-dornumersiel`) | 7° | 285° |
| Büsum – Perlebucht (`de-busum-perlebucht`) | 215° | 130° |
| Fehmarn – Gold (`de-fehmarn-gold`) | 291° | 15° |
| Husum – Dockkoog (`de-husum-dockkoog`) | 274° | 190° |
| Föhr – Nieblum (`de-fohr-nieblum`) | 192° | 110° |
| Sylt – Hörnum Möwennest (`de-sylt-hornum-mowennest`) | 95° | 180° |
| Chiclana – Sancti Petri (`es-chiclana-sancti-petri`) | 208° | 125° |
| L'Hospitalet de l'Infant (`es-l-hospitalet-de-l-infant`) | 171° | 255° |
| Beauduc (`fr-beauduc`) | 246° | 330° |
| La Teste – La Salie (`fr-la-teste-la-salie`) | 269° | 185° |
| Oléron – Gatseau (`fr-oleron-gatseau`) | 153° | 235° |
| Saint-Jean-de-Monts – Estacade (`fr-saint-jean-de-monts-estacade`) | 210° | 125° |
| Saint-Brevin-les-Pins (`fr-saint-brevin-les-pins`) | 234° | 150° |
| Saint-Brevin – Le Pointeau (`fr-saint-brevin-le-pointeau`) | 272° | 190° |
| Black Rock Sands (`gb-black-rock-sands`) | 212° | 295° |
| Findhorn (`gb-findhorn`) | 358° | 275° |
| Elafonisi (`gr-elafonisi`) | 218° | 300° |
| Fanes (`gr-fanes`) | 309° | 225° |
| Alepoxori (Gulf of Alkyonides) (`gr-alepoxori-gulf-of-alkyonides`) | 342° | 260° |
| Poolbeg (Shelly Banks) (`ie-poolbeg-shelly-banks`) | 172° | 255° |
| Enniscrone (`ie-enniscrone`) | 339° | 255° |
| Moulay Bouzerktoun (`ma-moulay-bouzerktoun`) | 264° | 180° |
| Den Helder – Huisduinen (`nl-den-helder-huisduinen`) | 294° | 210° |

## Gusty, not offshore: scored 0 today, but you'd drift onto land

| Spot | Beach faces | Winds (from) | Comes over land |
|---|---|---|---|
| Copenhagen – Amager Strandpark (`dk-copenhagen-amager-strandpark`) | 69° | 185–215°, 280–310° | 185–215°, 280–310° |
| Fuerteventura – Majanicho (`es-fuerteventura-majanicho`) | 1° | 120–150°, 215–245° | 120–150°, 215–245° |
| Menorca – Cala Tirant (`es-menorca-cala-tirant`) | 357° | 115–145°, 210–240° | 115–145°, 210–240° |
| Les Hemmes de Marck (`fr-les-hemmes-de-marck`) | 357° | 115–145°, 210–240° | 115–145°, 210–240° |
| Walney Island – Earnse Bay (`gb-walney-island-earnse-bay`) | 176° | 30–60°, 295–325° | 30–60°, 295–325° |
| Korfos (`gr-korfos`) | 197° | 50–80°, 315–345° | 50–80°, 315–345° |
| Kalafati (`gr-kalafati`) | 145° | 0–30°, 265–295° | 0–30°, 265–295° |
| Nafplio (Karathona) (`gr-nafplio-karathona`) | 97° | 215–245°, 310–340° | no |
| Tramore (`ie-tramore`) | 225° | 340–10°, 75–105° | 345–10°, 75–105° |
| Lista (`no-lista`) | 225° | 340–10°, 75–105° | 340–10°, 75–105° |
| Gijón – El Arbeyal (`es-gijon-el-arbeyal`) | 80° | 195–220°, 290–320° | 195–220°, 290–320° |
| Afiartis – Makry Gialos (`gr-afiartis-makry-gialos`) | 97° | 215–240°, 310–340° | 215–240°, 310–340° |
| Downings (`ie-downings`) | 195° | 55–75°, 310–340° | 55–75°, 310–340° |
| Amrum – Wittdün Badebucht (`de-amrum-wittdun-badebucht`) | 121° | 335–5°, 240–255° | 335–5°, 240–255° |
| Gorliz (`es-gorliz`) | 316° | 75–90°, 170–200° | 75–90°, 170–200° |
| Marseille – Pointe Rouge (`fr-marseille-pointe-rouge`) | 323° | 80–110°, 190–205° | 80–110°, 190–205° |
| Carro (`fr-carro`) | 227° | 345–0°, 80–110° | 345–0°, 80–110° |
| Mellieħa Bay (Għadira) (`mt-melliea-bay-gadira`) | 66° | 185–205°, 285–310° | 185–205°, 285–310° |
| Ballyholme (Bangor) (`gb-ballyholme-bangor`) | 347° | 105–130°, 215–230° | 105–130°, 215–230° |
| Gran Canaria – Arinaga (`es-gran-canaria-arinaga`) | 128° | 355–10°, 245–265° | 355–10°, 245–265° |
| Lanzarote – Costa Teguise (`es-lanzarote-costa-teguise`) | 124° | 345–5°, 240–255° | 345–5°, 240–255° |
| Palamós (La Fosca) (`es-palamos-la-fosca`) | 118° | 340–0°, 235–250° | 340–0°, 235–250° |
| Santa Cristina (Oleiros) (`es-santa-cristina-oleiros`) | 16° | 135–155°, 245–260° | 135–155°, 245–260° |
| Primel-Trégastel (`fr-primel-tregastel`) | 278° | 50–65°, 145–160° | 50–65°, 145–160° |
| Rügen – Schaprode (`de-rugen-schaprode`) | 9° | 220–250° | 220–250° |
| Menorca – Punta Prima (`es-menorca-punta-prima`) | 145° | 0–30° | 0–30° |
| L'Escala (Platja dels Riells) (`es-l-escala-platja-dels-riells`) | 46° | 260–290° | 260–290° |
| Ereaga (Getxo) (`es-ereaga-getxo`) | 283° | 40–70° | 40–70° |
| Laida (Mundaka) (`es-laida-mundaka`) | 292° | 50–80° | 50–80° |
| Bassin d'Arcachon – La Hume (`fr-bassin-d-arcachon-la-hume`) | 305° | 65–95° | 65–95° |
| Brest – Moulin Blanc (`fr-brest-moulin-blanc`) | 171° | 25–55° | 25–55° |
| Jonville (Réville) (`fr-jonville-reville`) | 122° | 240–270° | 240–270° |
| Bantham (`gb-bantham`) | 292° | 145–175° | no |
| Felixstowe Ferry (`gb-felixstowe-ferry`) | 99° | 215–245° | 215–245° |
| Belhaven Bay (`gb-belhaven-bay`) | 46° | 260–290° | 260–290° |
| Ftelia (`gr-ftelia`) | 21° | 235–265° | 235–265° |
| Anavyssos (`gr-anavyssos`) | 142° | 355–25° | 355–25° |
| Lavrio (`gr-lavrio`) | 80° | 200–230° | 200–230° |
| Vouliagmeni (`gr-vouliagmeni`) | 92° | 210–240° | 225–240° |
| Lefkandi (`gr-lefkandi`) | 119° | 235–265° | 235–265° |
| Premantura (Kamenjak) (`hr-premantura-kamenjak`) | 125° | 340–10° | 340–10° |
| Sutton – Burrow Beach (`ie-sutton-burrow-beach`) | 19° | 135–165° | 135–165° |
| Mulranny (`ie-mulranny`) | 199° | 50–80° | 50–80° |
| Belmullet – Elly Bay (`ie-belmullet-elly-bay`) | 46° | 165–195° | 165–195° |
| Narin – Portnoo (`ie-narin-portnoo`) | 282° | 40–70° | no |
| Magheraroarty (`ie-magheraroarty`) | 322° | 80–110° | 80–110° |
| Capo Mannu (`it-capo-mannu`) | 289° | 45–75° | 45–75° |
| Dakhla – Dune Blanche (`ma-dakhla-dune-blanche`) | 217° | 70–100° | 70–100° |
| Oostvoorne (`nl-oostvoorne`) | 260° | 15–45° | 15–45° |
| IJmuiden (`nl-ijmuiden`) | 248° | 100–130° | 100–130° |
| Vila Praia de Âncora (`pt-vila-praia-de-ancora`) | 255° | 105–135° | 105–135° |
| Sylt – List (Königshafen) (`de-sylt-list-konigshafen`) | 40° | 255–280° | 255–280° |
| Patos (Nigrán) (`es-patos-nigran`) | 330° | 85–110° | 85–110° |
| Aguieira (Ría de Muros) (`es-aguieira-ria-de-muros`) | 341° | 100–125° | 100–125° |
| Figari – Baie de Figari (`fr-figari-baie-de-figari`) | 267° | 120–145° | 120–145° |
| Ajaccio – Capo di Feno (`fr-ajaccio-capo-di-feno`) | 246° | 105–130° | 105–130° |
| Crozon – Morgat (`fr-crozon-morgat`) | 113° | 330–355° | 330–355° |
| Tiree – Balephuil (`gb-tiree-balephuil`) | 217° | 335–0° | 335–0° |
| Tiree – Balevullin (`gb-tiree-balevullin`) | 335° | 195–220° | 195–220° |
| Elafonisi (`gr-elafonisi`) | 218° | 75–100° | 75–100° |
| Roundstone – Gurteen Bay (`ie-roundstone-gurteen-bay`) | 175° | 35–60° | 35–60° |
| Varberg – Apelviken (`se-varberg-apelviken`) | 236° | 95–120° | 95–120° |
| Borkum – Nordstrand (`de-borkum-nordstrand`) | 261° | 125–145° | 125–145° |
| Büsum – Perlebucht (`de-busum-perlebucht`) | 215° | 330–350° | 330–350° |
| Tenerife – El Médano (`es-tenerife-el-medano`) | 118° | 235–255° | 235–255° |
| Gijón – San Lorenzo (`es-gijon-san-lorenzo`) | 5° | 120–140° | 120–140° |
| Porto-Pollo – Plage du Taravo (`fr-porto-pollo-plage-du-taravo`) | 201° | 65–85° | 65–85° |
| Port-Saint-Louis – Carteau (`fr-port-saint-louis-carteau`) | 52° | 275–295° | 275–295° |
| Saint-Jean-de-Luz (`fr-saint-jean-de-luz`) | 313° | 175–195° | 175–195° |
| Port-Camargue – Plage Sud (`fr-port-camargue-plage-sud`) | 270° | 25–45° | 25–45° |
| Fouras – Plage Nord (`fr-fouras-plage-nord`) | 348° | 105–125° | 105–125° |
| Bénodet – Lagune du Letty (`fr-benodet-lagune-du-letty`) | 166° | 295–315° | 295–315° |
| Cayeux-sur-Mer – La Mollière (`fr-cayeux-sur-mer-la-molliere`) | 336° | 190–210° | 190–210° |
| Gravelines – Petit-Fort-Philippe (`fr-gravelines-petit-fort-philippe`) | 334° | 90–110° | 90–110° |
| Poole Harbour – Shore Road (`gb-poole-harbour-shore-road`) | 216° | 335–355° | 335–355° |
| Llangennith (Rhossili Bay) (`gb-llangennith-rhossili-bay`) | 310° | 65–85° | 65–85° |
| Kouremenos (Palaikastro) (`gr-kouremenos-palaikastro`) | 87° | 205–225° | 205–225° |
| Fehmarn – Lemkenhafen (Orther Reede) (`de-fehmarn-lemkenhafen-orther-reede`) | 225° | 90–105° | 90–105° |
| Sant Carles de la Ràpita (Badia dels Alfacs) (`es-sant-carles-de-la-rapita-badia-dels-alfacs`) | 176° | 45–60° | 45–60° |
| Bonifacio – Piantarella (`fr-bonifacio-piantarella`) | 86° | 205–220° | 205–220° |
| L'Île-Rousse – Plage Napoléon (`fr-l-ile-rousse-plage-napoleon`) | 24° | 140–155° | 140–155° |
| Bormes-les-Mimosas – Cabasson (`fr-bormes-les-mimosas-cabasson`) | 252° | 120–135° | 120–135° |
| Assérac – Pont-Mahé (`fr-asserac-pont-mahe`) | 234° | 350–5° | 350–5° |
| Trégunc – Kersidan (`fr-tregunc-kersidan`) | 185° | 55–70° | 55–70° |
| Crozon – Goulien (`fr-crozon-goulien`) | 271° | 30–45° | 30–45° |
| Cloughey (`gb-cloughey`) | 76° | 305–320° | 305–320° |
| Nin – Kraljičina plaža (`hr-nin-kraljicina-plaza`) | 358° | 115–130° | no |
| Garrylucas (`ie-garrylucas`) | 230° | 100–115° | 100–115° |
| Louisburgh – Carrownisky (`ie-louisburgh-carrownisky`) | 270° | 135–150° | 135–150° |
| Dunfanaghy – Killahoey (`ie-dunfanaghy-killahoey`) | 47° | 165–180° | 165–180° |
| Terschelling – Groene Strand (`nl-terschelling-groene-strand`) | 174° | 40–55° | 40–45° |
| Foz do Douro – Cabedelo (`pt-foz-do-douro-cabedelo`) | 258° | 125–140° | 125–140° |
