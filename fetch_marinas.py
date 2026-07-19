#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
fetch_marinas.py  —  Echte Daten fuer den Antifouling-Bewuchsatlas beschaffen.

Was das Skript tut (nur Python-Standardbibliothek, kein pip noetig):
  1. Laedt reale Sportboothaefen (leisure=marina) der deutschen Ost- und Nordseekueste
     ueber die OpenStreetMap-Overpass-API herunter.
  2. Schreibt  data/marinas.geojson   (reine Rohdaten, GeoJSON)
  3. Schreibt  data/harbors.js        (window.HARBORS_REAL im App-Schema)
        -> index.html nutzt diese Datei automatisch, falls vorhanden.
  4. (optional, --vendor) laedt Leaflet + Chart.js nach  vendor/  fuer Offline-Nutzung.

Aufruf:
    python fetch_marinas.py            # nur Daten
    python fetch_marinas.py --vendor   # Daten + Bibliotheken (Offline-Betrieb)

Hinweis zu Attributen: Koordinaten und Namen sind real (OSM). Liegeplatzzahlen
stammen aus dem OSM-Tag 'capacity', sonst geschaetzt. Verweilzeit (tau) und
Wasserkoerper (Vw) sind hydrographische Schaetzwerte je Gewaessertyp/Region und
werden fuer bereits kuratierte Haefen durch vetted Werte ersetzt.
"""

import json, os, sys, ssl, urllib.request, urllib.parse, math

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(HERE, "data")
VENDOR = os.path.join(HERE, "vendor")

OVERPASS_ENDPOINTS = [
    "https://overpass-api.de/api/interpreter",
    "https://overpass.kumi.systems/api/interpreter",
    "https://lz4.overpass-api.de/api/interpreter",
]

# Bounding-Boxen (Sued,West,Nord,Ost) fuer die deutsche Kueste
BBOXES = [
    (53.3, 8.0, 55.2, 14.6),   # Ost- und Nordsee gesamt
]

OVERPASS_Q = """[out:json][timeout:90];
(
  node["leisure"="marina"]({s},{w},{n},{e});
  way["leisure"="marina"]({s},{w},{n},{e});
  relation["leisure"="marina"]({s},{w},{n},{e});
);
out center tags;"""

# ------------------------------------------------------------------
# Kuratierte, fachlich gepruefte Haefen (App-Schema).
# Diese Attribute (Liegeplaetze, tau, Vw) haben Vorrang vor Schaetzungen.
# [Name, Region, lat, lon, Liegeplaetze, tau(d), Gewaessertyp, Vw(1e6 m3)]
# ------------------------------------------------------------------
CURATED = [
    ["Flensburg (Sonwik)","Ostsee SH",54.795,9.459,320,5,"Innenfoerde",6],
    ["Gluecksburg","Ostsee SH",54.836,9.548,150,3,"Foerde",5],
    ["Kappeln (Schlei)","Ostsee SH",54.661,9.940,700,8,"Schlei (Brackwasser)",3],
    ["Maasholm","Ostsee SH",54.681,10.006,300,6,"Schleimuendung",4],
    ["Damp","Ostsee SH",54.578,9.899,340,1.5,"offene Kueste",15],
    ["Eckernfoerde","Ostsee SH",54.472,9.837,300,3.5,"Bucht",20],
    ["Kiel-Schilksee (Olympiahafen)","Ostsee SH",54.427,10.174,1200,3,"Kieler Foerde",25],
    ["Laboe","Ostsee SH",54.404,10.224,900,2.5,"Foerde-Muendung",25],
    ["Heiligenhafen","Ostsee SH",54.371,11.011,1000,5,"Binnenmarina",2.5],
    ["Groemitz","Ostsee SH",54.150,10.964,800,2.5,"offene Bucht",18],
    ["Fehmarn (Burgtiefe)","Ostsee SH",54.400,11.192,600,5,"Binnensee",2],
    ["Neustadt (Ancora Marina)","Ostsee SH",54.100,10.804,1400,6,"Binnenmarina",3],
    ["Travemuende","Ostsee SH",53.958,10.872,800,4,"Trave-Aestuar",12],
    ["Wismar","Ostsee MV",53.896,11.458,300,5,"Wismarbucht",20],
    ["Kuehlungsborn","Ostsee MV",54.148,11.752,430,6,"Binnenbecken",1.5],
    ["Warnemuende (Hohe Duene)","Ostsee MV",54.183,12.098,920,3.5,"Warnow-Muendung",10],
    ["Rostock-Gehlsdorf","Ostsee MV",54.120,12.130,250,4.5,"Unterwarnow",8],
    ["Ribnitz-Damgarten","Ostsee MV",54.243,12.478,120,9,"Saaler Bodden",30],
    ["Barth","Ostsee MV",54.365,12.727,200,9,"Barther Bodden",25],
    ["Stralsund","Ostsee MV",54.313,13.096,250,5.5,"Strelasund",15],
    ["Barhoeft","Ostsee MV",54.431,13.023,90,3.5,"Sundmuendung",12],
    ["Breege (Ruegen)","Ostsee MV",54.607,13.300,260,6,"Breeger Bodden",20],
    ["Lauterbach (Ruegen)","Ostsee MV",54.343,13.494,300,7,"Greifswalder Bodden",60],
    ["Sassnitz","Ostsee MV",54.512,13.643,130,1.5,"offene Kueste",20],
    ["Greifswald-Wieck","Ostsee MV",54.096,13.451,300,8,"Ryck/Bodden",8],
    ["Peenemuende","Ostsee MV",54.140,13.762,220,7,"Peenestrom",15],
    ["Ueckermuende","Ostsee MV",53.740,14.052,200,10,"Stettiner Haff",80],
    ["Cuxhaven","Nordsee",53.869,8.710,300,0.5,"Elbmuendung (Tide)",50],
    ["Buesum","Nordsee",54.128,8.857,250,0.6,"Wattenmeer (Tide)",8],
    ["Husum","Nordsee",54.475,9.052,200,1.0,"Hafenbecken (Tide)",4],
    ["Wilhelmshaven","Nordsee",53.514,8.148,300,3,"Jadebusen (Tide)",40],
]

def haversine(a_lat,a_lon,b_lat,b_lon):
    R=6371.0
    p=math.pi/180
    dlat=(b_lat-a_lat)*p; dlon=(b_lon-a_lon)*p
    x=math.sin(dlat/2)**2+math.cos(a_lat*p)*math.cos(b_lat*p)*math.sin(dlon/2)**2
    return 2*R*math.asin(math.sqrt(x))

def region_for(lat,lon):
    if lon < 9.4:
        return "Nordsee"
    if lon < 11.5:
        return "Ostsee SH"
    return "Ostsee MV"

# Grobe hydrographische Schaetzung fuer NICHT kuratierte OSM-Haefen
REGION_DEFAULTS = {  # (tau, Vw, Typ)
    "Nordsee":   (1.0, 20, "Tidenkueste (geschaetzt)"),
    "Ostsee SH": (4.0, 12, "Ostseekueste (geschaetzt)"),
    "Ostsee MV": (6.0, 15, "Bodden/Kueste (geschaetzt)"),
}

def estimate_row(name, lat, lon, tags):
    reg = region_for(lat, lon)
    tau, vw, typ = REGION_DEFAULTS[reg]
    # Liegeplaetze aus OSM-Tag 'capacity', sonst Default
    berths = 200
    cap = tags.get("capacity") or tags.get("seamark:harbour:capacity")
    if cap:
        digits = "".join(ch for ch in str(cap) if ch.isdigit())
        if digits:
            berths = max(20, min(2000, int(digits)))
    # Bodden/Haff/Schlei -> schlechter Austausch
    low = (name or "").lower()
    if any(k in low for k in ["bodden","haff","schlei","achterwasser","boddenrand"]):
        tau, vw = 8.0, 30
        typ = "Bodden/Haff (geschaetzt)"
    return [name or "Marina", reg, round(lat,4), round(lon,4), berths, tau, typ, vw]

def http_post(url, data):
    body = urllib.parse.urlencode({"data": data}).encode("utf-8")
    req = urllib.request.Request(url, data=body,
        headers={"User-Agent":"Bewuchsatlas/1.0 (fachliche Arbeitsprobe)"})
    ctx = ssl.create_default_context()
    with urllib.request.urlopen(req, timeout=120, context=ctx) as r:
        return r.read().decode("utf-8")

def http_get(url):
    req = urllib.request.Request(url, headers={"User-Agent":"Bewuchsatlas/1.0"})
    ctx = ssl.create_default_context()
    with urllib.request.urlopen(req, timeout=120, context=ctx) as r:
        return r.read()

def fetch_overpass():
    elements = []
    for (s,w,n,e) in BBOXES:
        q = OVERPASS_Q.format(s=s,w=w,n=n,e=e)
        last = None
        for ep in OVERPASS_ENDPOINTS:
            try:
                print(f"  Overpass-Abfrage bei {ep} ...")
                txt = http_post(ep, q)
                js = json.loads(txt)
                elements += js.get("elements", [])
                last = None
                break
            except Exception as ex:
                last = ex
                print(f"    fehlgeschlagen: {ex}")
        if last:
            print("  ! Alle Overpass-Endpunkte fehlgeschlagen fuer diese BBox.")
    return elements

def build():
    os.makedirs(DATA, exist_ok=True)
    print("Lade reale Marinas von OpenStreetMap (Overpass) ...")
    elements = fetch_overpass()

    features, rows = [], []
    seen = []  # (lat,lon) zur Dublettenpruefung

    # 1) OSM-Elemente einlesen
    for el in elements:
        tags = el.get("tags", {})
        if el["type"] == "node":
            lat, lon = el.get("lat"), el.get("lon")
        else:
            c = el.get("center", {})
            lat, lon = c.get("lat"), c.get("lon")
        if lat is None or lon is None:
            continue
        if not (53.0 <= lat <= 55.6 and 6.0 <= lon <= 14.9):
            continue
        name = tags.get("name")
        # Dublette?
        if any(haversine(lat,lon,a,b) < 0.4 for a,b in seen):
            continue
        seen.append((lat,lon))
        features.append({"type":"Feature",
            "geometry":{"type":"Point","coordinates":[round(lon,5),round(lat,5)]},
            "properties":{"name":name, "capacity":tags.get("capacity"),
                          "source":"OSM", **{k:v for k,v in tags.items() if k.startswith("seamark")}}})
        rows.append(estimate_row(name, lat, lon, tags))

    print(f"  {len(rows)} reale Marinas aus OSM uebernommen.")

    # 2) Kuratierte Haefen einmischen: ersetzen nahegelegene Schaetzungen, sonst ergaenzen
    for cur in CURATED:
        cname, creg, clat, clon = cur[0], cur[1], cur[2], cur[3]
        replaced = False
        for i, r in enumerate(rows):
            if haversine(clat, clon, r[2], r[3]) < 2.0:
                rows[i] = cur[:]      # vetted Werte haben Vorrang
                replaced = True
                break
        if not replaced:
            rows.append(cur[:])

    # 3) Falls OSM komplett ausfiel: wenigstens kuratierte Daten nutzen
    if not elements:
        print("  OSM nicht erreichbar -> nutze ausschliesslich kuratierte Haefen.")
        rows = [c[:] for c in CURATED]

    rows.sort(key=lambda r: (r[1], r[0]))

    # GeoJSON schreiben
    geo = {"type":"FeatureCollection","features":features}
    with open(os.path.join(DATA,"marinas.geojson"),"w",encoding="utf-8") as f:
        json.dump(geo, f, ensure_ascii=False, indent=1)

    # harbors.js schreiben (fuer file://-Betrieb als JS-Global, nicht als fetch-JSON)
    js = "// Automatisch erzeugt von fetch_marinas.py — reale OSM-Standorte + kuratierte Attribute.\n"
    js += "// Schema: [Name, Region, lat, lon, Liegeplaetze, tau(d), Gewaessertyp, Vw(1e6 m3)]\n"
    js += "window.HARBORS_REAL = " + json.dumps(rows, ensure_ascii=False) + ";\n"
    with open(os.path.join(DATA,"harbors.js"),"w",encoding="utf-8") as f:
        f.write(js)

    print(f"Geschrieben: data/marinas.geojson ({len(features)} Features), "
          f"data/harbors.js ({len(rows)} Haefen).")
    print("index.html neu laden — die App nutzt jetzt die realen Daten automatisch.")

def fetch_vendor():
    os.makedirs(VENDOR, exist_ok=True)
    assets = {
        "leaflet.js":       "https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/leaflet.js",
        "leaflet.css":      "https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/leaflet.css",
        "chart.umd.min.js": "https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js",
    }
    for fn, url in assets.items():
        try:
            print(f"  lade {fn} ...")
            data = http_get(url)
            with open(os.path.join(VENDOR, fn), "wb") as f:
                f.write(data)
        except Exception as ex:
            print(f"    Fehler bei {fn}: {ex}")
    print("Vendor-Bibliotheken in vendor/ abgelegt (Offline-Betrieb moeglich).")

if __name__ == "__main__":
    build()
    if "--vendor" in sys.argv:
        fetch_vendor()
    print("Fertig.")
