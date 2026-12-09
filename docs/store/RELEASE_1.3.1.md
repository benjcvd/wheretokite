# Release 1.3.1: upload and submit

Build **1.3.1 (1)**, archived from local `main` at `9b6c30e` or later (WHE-320 water zone, WHE-324 wording, WHE-315 coverage message). Same catalogue as 1.3 (2), so the bundled spot list is safe. What changes since 1.3: the blue water zone on the spot map follows the real shore even when the pin sits in the sea (135 spots, 15 near Barcelona: L'Escala, Palamós, Salou, Cambrils, Agde…), and the full-screen map has a legend for the wind ring and the water.

The 1.4 (1) build already in TestFlight is the same code under the old number: ignore it, never attach it to a version.

## 1. Upload (5 min)

1. Open `App/WhereToKite.xcodeproj` in the main folder. Target → General: version **1.3.1**, build **1**. Signing team still set (it is at `9b6c30e`).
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
```

### French (France)

```
Des cartes de spot plus justes.
• La zone d'eau bleue suit désormais le vrai rivage, y compris quand la mise à l'eau est au ras de l'eau.
• Nouvelle légende sur la carte : l'anneau autour des flèches montre d'où vient le vent. Vert, ça marche pour le spot ; orange, side-off ; pas d'anneau, offshore.
```

### Spanish (Spain)

```
Mapas de spot más precisos.
• La zona de agua azul sigue ahora la costa real, también cuando la salida está al borde del agua.
• Nueva leyenda en el mapa: el anillo alrededor de las flechas muestra de dónde viene el viento. Verde funciona en el spot, naranja es side-offshore, sin anillo es offshore.
```

### Portuguese (Brazil)

```
Mapas de spot mais precisos.
• A zona de água azul agora segue a costa real, inclusive quando a entrada fica bem na beira da água.
• Nova legenda no mapa: o anel em volta das setas mostra de onde vem o vento. Verde funciona no spot, laranja é side-offshore, sem anel é offshore.
```
