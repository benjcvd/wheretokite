# Release 1.3.2: upload and submit

Build **1.3.2 (1)**, archived from `main` after the 13 Dec catalogue commit. 1.3.1 is live (10 Dec).

## What's in it

- **Spot list built in: 913 spots in 79 countries** (1.3.1 shipped 795 in 34). Riders already get it from the server on their next launch; 1.3.2 gives new installs the same list from the first second, offline included.
- **New countries:** Brazil (12), the Caribbean (Antigua, Aruba, Barbados, Bonaire, Bahamas, Cuba, Curaçao, Dominican Republic, Guadeloupe, Martinique, Puerto Rico, Turks and Caicos), Central and South America (Argentina, Belize, Chile, Colombia, Costa Rica, Ecuador, Nicaragua, Panama, Peru, Uruguay), Canada, Cape Verde, Kenya, Tanzania, Mauritius, Namibia, Tunisia, the Gulf (UAE, Oman, Qatar, Saudi Arabia), India, Sri Lanka, Thailand, Vietnam, Cambodia, the Philippines, New Zealand, New Caledonia, French Polynesia, Albania and Hungary.
- **Checked countries:** pins, water zones and winds re-checked country by country, with spots added in Australia, Bulgaria, Cyprus, Denmark, Estonia, Egypt, Latvia, Lithuania, Poland, Romania, Sweden, Turkey and South Africa. The French Atlantic and Med passes fixed Jonville and L'Île-Rousse and archived Sorlock. One French and one Moroccan spot were archived.
- **No app code change** for riders since 1.3.1 (only a new automated test).

Tested: engine tests (253) and app unit tests green on main; full catalogue build clean (no problems, Apple Maps agrees on 881 of 913, catalogue gate OK).

## 1. Upload (5 min)

1. Xcode → Window → Organizer → Archives → WhereToKite **1.3.2 (1)** (archived by the Lead).
2. **Distribute App** → **App Store Connect** → Upload.
3. Wait for Apple's "processing complete" email (10–30 min).

## 2. Create the version (5 min)

1. App Store Connect → Where To Kite → Distribution → **+** next to iOS App → version `1.3.2`.
2. Under **Build**, pick **1.3.2 (1)**.
3. Paste **What's New** below, once per language. The rest carries over from 1.3.1.
4. **Add for Review** → **Submit for Review**. "Automatically release this version" is fine.

## What's New

### English (U.S.)

```
More places to ride: 913 spots in 79 countries.
• New: Brazil, the Caribbean, Central and South America, Canada, Cape Verde, Kenya, Zanzibar, Mauritius, the Gulf, Sri Lanka, Southeast Asia, New Zealand and more.
• Every covered country re-checked: launch pins, water zones and wind directions.
```

### French (France)

```
Plus d'endroits où rider : 913 spots dans 79 pays.
• Nouveau : Brésil, Caraïbes, Amérique centrale et du Sud, Canada, Cap-Vert, Kenya, Zanzibar, Maurice, Golfe, Sri Lanka, Asie du Sud-Est, Nouvelle-Zélande et plus.
• Chaque pays couvert revérifié : points de mise à l'eau, zones d'eau et directions du vent.
```

### Spanish (Spain)

```
Más sitios donde navegar: 913 spots en 79 países.
• Nuevo: Brasil, el Caribe, Centroamérica y Sudamérica, Canadá, Cabo Verde, Kenia, Zanzíbar, Mauricio, el Golfo, Sri Lanka, el Sudeste Asiático, Nueva Zelanda y más.
• Todos los países cubiertos, revisados de nuevo: puntos de salida, zonas de agua y direcciones del viento.
```

### Portuguese (Brazil)

```
Mais lugares para velejar: 913 spots em 79 países.
• Novo: Brasil, Caribe, Américas Central e do Sul, Canadá, Cabo Verde, Quênia, Zanzibar, Maurício, o Golfo, Sri Lanka, Sudeste Asiático, Nova Zelândia e mais.
• Todos os países cobertos foram revisados: pontos de entrada, zonas de água e direções do vento.
```
