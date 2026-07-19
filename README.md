# Antifouling-Bewuchsatlas — GIS-Risikoscreening (Fachliche Arbeitsprobe UBA FG IV 1.2)

Interaktive, GIS-gestützte Web-App zum Umweltrisiko von Antifouling-Bioziden an deutschen Sportboothäfen. Statisch, **GitHub-Pages-tauglich** (Leaflet + Chart.js über CDN, kein Server nötig).

## Was die App zeigt
- **Leaflet-Karte** mit 31 realen Sportboothäfen (Ost- und Nordseeküste), Marker eingefärbt nach Risikoquotient RCR = PEC/Norm, Größe ∝ Liegeplätze.
- **Wirkstoffwahl** mit realen Bewertungsmaßstäben: Cybutryn (JD-UQN 0,0025 µg/L, RL 2013/39/EU), Kupfer (JD-UQN 4 µg/L, OGewV), DCOIT / Zinkpyrithion / Tralopyril (PNEC aus ECHA-Biozidbewertungen).
- **Emissionsmodell** (Steady-State-Box, MAMPEC-Prinzip) mit standortspezifischem Wasserkörper und Verweilzeit; Regler für Auswaschrate, Belegung, Volumen-Sensitivität.
- **Statistik & Validierung**: Risikoklassen-Verteilung, regionaler Vergleich, Treiber-Analyse (Emissionsdichte vs. RCR, Pearson r≈0,89), deskriptive Kennzahlen, Validierung gegen die reale UBA-Befundlage 2013 (35/50 Häfen über UQN) und offene Schwachstellen-/Ausbau-Diskussion.

## Kernaussage (Default-Parameter)
Bei Cybutryn überschreiten 94 % der Häfen die Norm — nur die stark durchspülten Nordsee-Tidehäfen (Cuxhaven, Sassnitz) bleiben darunter. Die größten Hotspots sind reale, kompakte Binnenmarinas (Neustadt/Ancora, Heiligenhafen, Kühlungsborn, Fehmarn). Treiber ist die **Emissionsdichte** (Boote je Wasservolumen), moduliert durch den Wasseraustausch — konsistent mit dem EU-Verbot von Cybutryn.

## Veröffentlichen (GitHub Pages)
1. `index.html` (+ `.nojekyll`) ins Repo pushen.
2. Settings → Pages → Branch `main` / root → Save. Seite unter `https://<user>.github.io/<repo>/`.

## Dateien
- `index.html` — die GIS-App (Hauptdeliverable).
- `fetch_marinas.py` — lädt **echte** Marina-Daten (OpenStreetMap/Overpass) herunter und erzeugt `data/harbors.js` + `data/marinas.geojson`.
- `stellenanzeige.html` — aufbereitete Stellenanzeige.
- `fachliche-arbeitsprobe.html` — erste, kartenlose Demo-Version.
- `build_site.R` — R-Generator für die Stellenanzeige-Seite.

## Echte Daten nachladen
```bash
python fetch_marinas.py            # reale OSM-Marinas -> data/harbors.js
python fetch_marinas.py --vendor   # zusätzlich Leaflet/Chart.js -> vendor/ (Offline-Betrieb)
```
Nur Python-Standardbibliothek, kein `pip` nötig. Nach dem Lauf `index.html` neu laden — die App erkennt `data/harbors.js` (`window.HARBORS_REAL`) automatisch und nutzt die realen Standorte. Ohne den Lauf verwendet die App die eingebetteten 31 kuratierten Häfen. Koordinaten/Namen sind real (OSM); Liegeplätze aus dem `capacity`-Tag oder geschätzt; τ und Vw hydrographische Schätzwerte je Gewässertyp (kuratierte Häfen behalten geprüfte Werte).

## Karte lädt nicht?
Die App bezieht Leaflet/Chart.js über CDN (mehrere Spiegel mit Fallback). Bei Offline-Nutzung oder blockierten CDNs bleibt die Karte leer — dann `python fetch_marinas.py --vendor` ausführen (legt die Bibliotheken lokal in `vendor/` ab) und neu laden. Die Kartenkacheln selbst benötigen weiterhin eine Internetverbindung.

## Datengrundlage & Grenzen
Standorte real (OSM/Wikipedia); Liegeplatzzahlen, Verweilzeiten und Wasserkörper genähert bzw. aus Gewässertyp abgeleitet. Das Modell ist ein **Screening** zur relativen Priorisierung, keine regulatorische Bewertung. Normen/PNEC und die UBA-2013-Befundlage sind real und im Statistik-Tab zitiert.

Quellen: UBA (Antifouling-Mittel; Biozide in der Umwelt), RL 2013/39/EU, OGewV Anlage 6, ECHA-Biozidbewertungen.
