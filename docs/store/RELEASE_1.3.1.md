# Release 1.3.1: upload and submit

Build **1.3.1 (1)**, archived from local `main` at `5553a31` or later. Same catalogue as 1.3 (2), so the bundled spot list is safe. What's in it, and nothing else:

- **Water zone (WHE-320):** the blue zone on the spot map follows the real shore even when the pin sits in the sea (135 spots, 15 near Barcelona: L'Escala, Palamós, Salou, Cambrils, Agde…).
- **Map legend:** the full-screen map explains the wind ring (green works here, orange side-offshore, no ring offshore), in a small box at the top right.
- **Wind chart wording (WHE-324):** the grey band reads "possible wind range".
- **Coverage message (WHE-315):** in a partly covered country (the US, for example), the app names the covered regions instead of saying the area isn't covered.

Not in it: the Directions redesign (WHE-325, reverted, the menu is unchanged) and any forecast change (WHE-326 kept the three-model average; the model study runs separately).

Tested: engine tests (252) and app unit tests (47) green on main; you tried it on your phone on 9 Dec.

The 1.4 (1) build already in TestFlight is the same code under the old number: ignore it, never attach it to a version.

## 1. Upload (5 min)

1. Open `App/WhereToKite.xcodeproj` in the main folder. Target → General: version **1.3.1**, build **1**. Signing team still set (checked at `5553a31`).
2. Scheme destination **Any iOS Device (arm64)** → **Product → Archive**.
3. Organizer → WhereToKite **1.3.1 (1)** → **Distribute App** → **App Store Connect** → Upload.
4. Wait for Apple's "processing complete" email (10–30 min).

## 2. Create the version (5 min)

1. App Store Connect → Where To Kite → Distribution → **+** next to iOS App → version `1.3.1`.
2. Under **Build**, pick **1.3.1 (1)**.
3. Paste **What's New** below, once per language. The rest of the page (screenshots, texts) carries over from 1.3.
4. **Add for Review** → **Submit for Review**. Release: "Automatically release this version" is fine for a fix.

## Optional: TestFlight for next time

Your Internal group has **no testers**, so no build ever reaches your phone through TestFlight. TestFlight → Internal → Testers → **+** → add yourself. After that, every build uploaded from Xcode lands on your phone automatically.

## What's New

### English (U.S.)

```
Sharper spot maps.
• The blue water zone now follows the real shoreline, including where the launch sits right at the water's edge.
• New map legend: the ring around the wind arrows shows where the wind comes from. Green works for the spot, orange is side-offshore, no ring means offshore.
• Clearer wind chart: the grey band now reads "possible wind range".
• In partly covered countries, the app now names the regions it covers.
```

### French (France)

```
Des cartes de spot plus justes.
• La zone d'eau bleue suit désormais le vrai rivage, y compris quand la mise à l'eau est au ras de l'eau.
• Nouvelle légende sur la carte : l'anneau autour des flèches montre d'où vient le vent. Vert, ça marche pour le spot ; orange, side-off ; pas d'anneau, offshore.
• Graphique du vent plus clair : la bande grise montre le vent possible, du plus faible au plus fort.
• Dans les pays partiellement couverts, l'app cite les régions couvertes.
```

### Spanish (Spain)

```
Mapas de spot más precisos.
• La zona de agua azul sigue ahora la costa real, también cuando la salida está al borde del agua.
• Nueva leyenda en el mapa: el anillo alrededor de las flechas muestra de dónde viene el viento. Verde funciona en el spot, naranja es side-offshore, sin anillo es offshore.
• Gráfico de viento más claro: la banda gris indica «rango de viento posible».
• En los países con cobertura parcial, la app nombra las regiones cubiertas.
```

### Portuguese (Brazil)

```
Mapas de spot mais precisos.
• A zona de água azul agora segue a costa real, inclusive quando a entrada fica bem na beira da água.
• Nova legenda no mapa: o anel em volta das setas mostra de onde vem o vento. Verde funciona no spot, laranja é side-offshore, sem anel é offshore.
• Gráfico de vento mais claro: a faixa cinza mostra a variação possível do vento.
• Em países com cobertura parcial, o app mostra as regiões cobertas.
```
