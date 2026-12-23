# Evidence for the spots review (WHE-568)

Catalogue: `Data/spots.json`, 942 spots, commit 79d54da.

## Pins moved over 400 m

Distance from the published pin to the nearest edge of the map element (its bounding box) named in the CSV; 806 rows with an `osm:` id. A long distance is a prompt to look, not proof of an error.

| Metres | Spot | Tier |
|---|---|---|
| 2565 | dk-rm-snderstrand | pro |
| 1556 | lt-svencele-curonian-lagoon | free |
| 1482 | ar-punta-rasa | pro |
| 1290 | nl-amstelmeer | pro |
| 1263 | lv-lilaste | pro |
| 1220 | pt-murtosa-ria-de-aveiro | free |
| 1117 | de-saal-saaler-bodden | pro |
| 1108 | mu-le-morne-lagoon | free |
| 1031 | fr-cayeux-sur-mer-la-molliere | pro |
| 975 | dk-fan-rindby | free |
| 974 | es-corrubedo-a-ladeira | pro |
| 927 | au-safety-bay | free |
| 911 | pt-lagoa-de-obidos | free |
| 897 | fr-port-saint-louis-carteau | pro |
| 861 | de-born-saaler-bodden | pro |
| 850 | kh-kep-thmey-kampot | free |
| 829 | it-porto-pollo | free |
| 734 | nl-oostvoornse-meer | pro |
| 705 | de-heiligenhafen | free |
| 700 | fr-gavres | free |
| 687 | nl-terschelling-noordzee | free |
| 663 | tc-long-bay-beach | free |
| 631 | do-playa-buen-hombre | pro |
| 612 | gb-beadnell-bay | free |
| 575 | fr-les-hemmes-de-marck | free |
| 547 | it-punta-trettu | free |
| 511 | de-sylt-list-konigshafen | free |
| 499 | gb-st-annes | free |
| 492 | gr-korfos | free |
| 413 | ma-oualidia | pro |

## Spots no search can return

`access: ferry`, no `island`, and outside every island outline. Favourites skip this filter.

- ae-dubai-kite-beach (free)
- ae-umm-al-quwain-kite-beach (free)
- ar-villa-gesell (free)
- ar-monte-hermoso (free)
- ar-punta-rasa (pro)
- ca-squamish-spit (free)
- ca-nitinat-lake (pro)
- ca-cherry-beach-toronto (pro)
- cl-matanzas (free)
- cl-la-vega-de-pupuya (pro)
- cl-infiernillo-pichilemu (pro)
- co-cabo-de-la-vela (free)
- co-mayapo (free)
- co-la-boquilla-cartagena (free)
- co-lago-calima-darien (free)
- cr-playa-copal-bahia-salinas (free)
- cr-lake-arenal (free)
- cv-sal-kite-beach-costa-da-fragata (free)
- ec-santa-marianita (free)
- gr-prasonisi (free)
- in-morjim (free)
- ke-diani-beach (free)
- ke-watamu-kite-beach-garoda (free)
- ke-kilifi-bofa-beach (pro)
- na-walvis-bay-lagoon (free)
- pa-punta-chame (free)
- pe-paracas-bay (free)
- pe-mancora (free)
- pe-los-organos (free)
- qa-fuwairit-kite-beach (free)
- sa-shoaiba-lagoon (free)
- th-pak-nam-pran (free)
- th-hua-hin (free)
- uy-la-paloma-la-aguada (free)
- uy-laguna-garzon (free)
- uy-punta-del-este-playa-mansa (pro)
- ve-adicora-paraguana (free)
- vn-mui-ne (free)
- vn-ninh-chu-bay-phan-rang (free)

CLI check, 23 Dec: `kite --from <place> --drive 60 or 90 --day tomorrow --slot afternoon --all` from Dubai, Mui Ne, Diani, Cartagena, Vancouver, Hua Hin and Manama gave 0 in reach. Manama is a separate case: Amwaj is on an island outline with a causeway.

## Closures in notes only

Word search on the CSV `notes` (closure word and summer word in one sentence), no `banned`, no `before_you_go`. Some concern a neighbouring beach or part of the beach (Petrol Beach, Men Du, Port-Camargue).

- de-laboe
- de-amrum-wittdun-badebucht
- es-el-palmar-vejer
- es-chiclana-sancti-petri
- es-a-lanzada
- es-rota-playa-de-la-luz
- fr-le-touquet
- fr-lancieux
- fr-lac-du-der-giffaumont
- fr-wimereux-pointe-aux-oies
- fr-cayeux-sur-mer-la-molliere
- fr-colleville-montgomery
- fr-langrune-sur-mer
- fr-courseulles-sur-mer
- fr-ver-sur-mer
- fr-deauville
- fr-saint-jacut-le-rougeret
- fr-ile-tudy
- fr-le-ster
- fr-tregunc-kersidan
- fr-la-trinite-sur-mer-men-du
- fr-la-turballe-pen-bron
- fr-carnac-grande-plage
- fr-carnon-petit-travers
- fr-figari-baie-de-figari
- fr-villeneuve-les-maguelone-maguelone
- fr-le-grau-du-roi-le-boucanet
- fr-port-camargue-plage-sud
- fr-lozari
- hr-premantura-kamenjak
- ie-rosses-point
- it-cagliari-poetto
- it-cagliari-petrol-beach
- mt-melliea-bay-gadira
- nl-stavoren
- nl-vlissingen-nollenstrand
- pt-lagoa-de-obidos
- pt-peniche-baleal

## Windy hours the app calls offshore

Open-Meteo archive, 183 spots (nearly all outside Europe, plus the Canaries and Madeira), weeks of 12 Jan, 13 Apr, 13 Jul and 12 Oct 2026, 9:00–18:00, hours of 11 kn or more. Share where the angle to the beach is over 100° (the intermediate, side-shore-only limit). The archive grid is coarse, so local thermals and funnelling are missed. Median of all spots: 12%.

| Share | Spot | Windy hours | Mean wind from | Beach faces |
|---|---|---|---|---|
| 100% | tt-pigeon-point | 203 | 97° | 266° |
| 100% | nc-plage-de-poe | 33 | 140° | 270° |
| 100% | br-icarai-de-amontada | 174 | 92° | 324° |
| 100% | bq-atlantis-beach | 233 | 94° | 245° |
| 100% | aw-fisherman-s-huts | 270 | 89° | 253° |
| 99% | es-lanzarote-playa-honda | 137 | 11° | 161° |
| 99% | tr-gokceada-aydnck | 92 | 34° | 197° |
| 99% | mu-le-morne-lagoon | 138 | 111° | 290° |
| 98% | tc-long-bay-beach | 160 | 95° | 238° |
| 96% | co-cabo-de-la-vela | 255 | 67° | 201° |
| 93% | eg-soma-bay | 134 | 351° | 134° |
| 93% | br-sao-miguel-do-gostoso | 194 | 116° | 354° |
| 93% | es-fuerteventura-sotavento | 122 | 355° | 131° |
| 93% | es-fuerteventura-costa-calma | 122 | 355° | 129° |
| 92% | pa-punta-chame | 157 | 339° | 141° |
| 92% | ma-dakhla-speed-spot-pk25-camps | 221 | 22° | 266° |
| 88% | ma-dakhla-dune-blanche | 211 | 26° | 217° |
| 81% | es-gran-canaria-bahia-feliz | 105 | 50° | 166° |
| 81% | ma-tangier-achakar-cap-spartel | 62 | 81° | 290° |
| 80% | ma-moulay-bouzerktoun | 112 | 14° | 264° |
| 79% | eg-makadi-bay-makadi-palace | 121 | 349° | 115° |
| 75% | pt-porto-santo | 173 | 21° | 150° |
| 74% | mx-isla-blanca | 19 | 354° | 116° |
| 71% | ma-sidi-kaouki | 122 | 6° | 260° |
| 69% | co-mayapo | 181 | 77° | 330° |
| 68% | nz-lyall-bay | 225 | 336° | 156° |
| 67% | nz-orewa-beach | 82 | 273° | 70° |
| 66% | za-jeffreys-bay | 59 | 206° | 108° |
| 65% | ec-santa-marianita | 26 | 208° | 313° |
| 65% | jp-yonaha-maehama | 82 | 104° | 230° |
| 63% | lk-kalpitiya-kappalady | 168 | 240° | 347° |
| 62% | uy-laguna-garzon | 98 | 173° | 349° |
| 61% | es-lanzarote-costa-teguise | 141 | 12° | 124° |
| 61% | ca-dune-du-sud-magdalen-islands | 223 | 240° | 114° |
| 60% | ma-moulay-bousselham | 25 | 342° | 187° |
| 59% | cu-cayo-santa-maria | 196 | 75° | 328° |
| 57% | us-nags-head-jockey-s-ridge-sound-side | 56 | 345° | 232° |
| 56% | za-langebaan-lagoon | 110 | 229° | 96° |
| 54% | ma-dakhla-oum-labouir-westpoint | 229 | 20° | 274° |
| 52% | ar-punta-rasa | 119 | 135° | 46° |
| 50% | eg-el-gouna-mangroovy-beach | 123 | 345° | 90° |
