# protomaps-how-it

A complete, battle-tested guide and ready-to-run **100% offline vector map viewer** powered by **Protomaps**, **PMTiles**, and **MapLibre GL**.

This repository demonstrates how to extract regional map slices from the ~120 GB global OpenStreetMap dataset without downloading the entire planet, verify archive integrity, and serve crisp vector maps completely offline via Apache/WAMP/Nginx (using HTTP Range Requests) — **with zero external internet calls and no dedicated tile server required**.

> **Included Demo Map:** `viewer/england_wales_z10.pmtiles` (~42.5 MB, Zoom 0–10 covering England & Wales) is bundled directly in this repository so you can test the offline viewer immediately.

---

## Repository Structure

```text
protomaps-how-it/
├── viewer/
│   ├── index.html                  # 100% offline MapLibre GL + PMTiles viewer
│   ├── .htaccess                   # Apache / WAMP CORS & HTTP Range Request headers
│   ├── maplibre-gl.js              # Local MapLibre GL JS (~803 KB)
│   ├── maplibre-gl.css             # Local MapLibre GL CSS (~65 KB)
│   ├── pmtiles.js                  # Local PMTiles protocol handler (~51 KB)
│   └── england_wales_z10.pmtiles   # Bundled demo extract (England & Wales, Zoom 0–10, ~42.5 MB)
├── scripts/
│   ├── extract-uk-samples.ps1      # PowerShell script to extract UK / England & Wales builds
│   └── verify-offline-libs.ps1     # Verifies local JS/CSS assets are valid (not HTML redirects)
├── README.md
└── .gitignore
```

---

## 1. Official Resources

* **Protomaps Documentation:** https://docs.protomaps.com/
* **Daily Planet Builds:** https://maps.protomaps.com/builds
* **CLI Tool (`go-pmtiles`):** https://github.com/protomaps/go-pmtiles/releases
* **Online PMTiles Inspector:** https://protomaps.github.io/PMTiles/
* **Basemaps & Styles:** https://github.com/protomaps/basemaps

---

## 2. Technical Evaluation: Offline & Prepper Disk Usage

Unlike legacy raster tile pyramids (`.png` folders containing millions of tiny files), **Protomaps** stores vector geometries in a single compressed **PMTiles** archive.

| Feature | Status | Offline / Field Readiness |
| :--- | :--- | :--- |
| **Single-File Architecture** | Excellent | One `.pmtiles` file replaces millions of tile files; trivial to back up and copy. |
| **Regional Extraction (`extract`)** | Excellent | Downloads only your target `--bbox` via HTTP Range requests (tens of MB instead of 120+ GB). |
| **Up-to-date Data** | Excellent | Daily builds derived from OpenStreetMap and Natural Earth. |
| **Address Search (Geocoding)** | **No** | Vector basemap layers only (`earth`, `water`, `landuse`, `buildings`, `roads`, `boundaries`). |
| **Turn-by-Turn Routing** | **No** | Visual map only; pair with Organic Maps or OsmAnd on mobile for offline GPS navigation. |

---

## 3. Quick Start: Run the Included Offline Viewer

### Option A: Apache / WAMP / XAMPP (No Extra Server Needed)
1. Copy the `viewer/` folder into your web server root (e.g., `htdocs/protomaps/` or `www/protomaps/`).
2. Ensure Apache `mod_headers` and `AllowOverride All` are enabled so `viewer/.htaccess` can expose HTTP Range headers:
   ```apache
   Header set Access-Control-Allow-Origin "*"
   Header set Access-Control-Allow-Headers "Range"
   Header set Access-Control-Expose-Headers "Content-Range, Content-Length, Accept-Ranges"
   ```
3. Open `http://localhost/protomaps/viewer/` in your browser.

### Option B: Any Static HTTP Server with Range Support
If you are not using Apache/WAMP, serve the `viewer/` directory using any static HTTP server that supports **HTTP Range Requests** and **CORS** (e.g., Nginx, Caddy, or Node's `http-server`):
```powershell
npx http-server ./viewer -p 8080 --cors
```
*(Note: Plain `python -m http.server` does **not** support HTTP `Range` requests on all versions, and `pmtiles.exe serve` only serves vector tiles rather than `index.html`. Use Apache, Nginx, Caddy, or `http-server` to host `viewer/index.html`.)*

---

## 4. Extracting Your Own Regional Maps (`go-pmtiles`)

1. Download the `go-pmtiles` binary for your OS from [go-pmtiles releases](https://github.com/protomaps/go-pmtiles/releases) (e.g., `go-pmtiles_[version_last]_Windows_x86_64.zip`) and place `pmtiles.exe` in your working folder.
2. Check https://maps.protomaps.com/builds for the latest daily `.pmtiles` URL (e.g., `https://build.protomaps.com/20261201.pmtiles`).

> **Windows PowerShell Note:** PowerShell blocks running executables in the current directory by name alone. Always prefix commands with **`.\`** (e.g., `.\pmtiles.exe extract ...`).

### Zoom Level Guide
* **Zoom 0–10:** Country borders, major cities, motorways, rivers, and large lakes.
* **Zoom 11–13:** Regional roads, towns, and landuse details.
* **Zoom 14:** Neighborhood street networks.
* **Zoom 15:** Full building footprints and dense urban detail.

### Verified Extraction Command (Bundled Demo)

**England & Wales (Zoom 0–10 | File Size: 42.5 MB / 44,568,835 bytes):**
```powershell
.\pmtiles.exe extract https://build.protomaps.com/20261201.pmtiles england_wales_z10.pmtiles --bbox=-5.75,49.90,1.80,55.85 --maxzoom=10
```

*(Important: Always leave a space between `--bbox=...` and `--maxzoom=...`. Writing `55.85--maxzoom=10` without a space causes `invalid bbox: strconv.ParseFloat`.)*

### Reference `--bbox` & Sample `{z}/{x}/{y}.mvt` Coordinates

```powershell
.\pmtiles.exe extract https://build.protomaps.com/yyyymmdd.pmtiles {your_country}_{zoom00}.pmtiles --bbox={minlon},{minlat},{maxlon},{maxlat} --maxzoom=00
```

Use the table below as a starting point for extracting other well-known countries/cities or testing tile endpoints (`http://localhost:8080/<archive>/{z}/{x}/{y}.mvt` when running `pmtiles serve`):

| Region / City | `--bbox` (`minLon,minLat,maxLon,maxLat`) | Recommended `--maxzoom` | Sample Tile (`/{z}/{x}/{y}.mvt`) |
| :--- | :--- | :---: | :--- |
| **England & Wales** *(Included)* | `-5.75,49.90,1.80,55.85` | `10` | `/10/511/340.mvt` *(London)* |
| **United Kingdom (Full)** | `-8.65,49.85,1.80,60.86` | `10` | `/10/511/340.mvt` *(London)* |
| **Switzerland** | `5.95,45.81,10.50,47.81` | `12` | `/10/536/359.mvt` *(Bern)* |
| **Netherlands** | `3.35,50.75,7.23,53.56` | `12` | `/10/525/336.mvt` *(Amsterdam)* |
| **Türkiye** | `25.60,35.80,44.85,42.15` | `13` | `/10/594/383.mvt` *(Istanbul)* |
| **Paris (Metro)** | `2.15,48.75,2.55,48.95` | `14` | `/10/518/352.mvt` |
| **New York City** | `-74.26,40.49,-73.70,40.92` | `14` | `/10/301/385.mvt` |
| **Tokyo (Metro)** | `139.45,35.50,139.95,35.85` | `14` | `/10/909/403.mvt` |
| **Istanbul (Detail)** | `27.95,40.80,29.95,41.60` | `15` | `/10/594/383.mvt` |

---

## 5. Verifying Archive Size & Integrity (`pmtiles show`)

After extracting an archive, always verify tile counts, bounds, zoom range, and metadata with `.\pmtiles.exe show`:

### Output: `england_wales_z10.pmtiles` (44,568,835 bytes / 42.5 MB)
```powershell
PS ...\protomaps\go-pmtiles_1.31.2_Windows_x86_64> .\pmtiles.exe show england_wales_z10.pmtiles
pmtiles spec version: 3
tile type: mvt
bounds: (long: -5.750000, lat: 49.900000) (long: 1.800000, lat: 55.850000)
min zoom: 0
max zoom: 10
center: (long: -1.975000, lat: 52.875000)
center zoom: 0
addressed tiles count: 947
tile entries count: 837
tile contents count: 739
clustered: true
internal compression: gzip
tile compression: gzip
planetiler:osm:osmosisreplicationurl https://planet.osm.org/replication/hour/
name Protomaps Basemap
planetiler:buildtime 2026-03-28T14:41:39.524Z
planetiler:githash 0e5588c4a6e8c29a270a33afe8df62027d889604
planetiler:osm:osmosisreplicationseq 124677
planetiler:version 0.10.2
type baselayer
version 4.15.2
vector_layers <object, use --metadata to view full JSON metadata>
attribution <a href="https://www.openstreetmap.org/copyright" target="_blank">&copy; OpenStreetMap</a>
description Basemap layers derived from OpenStreetMap and Natural Earth
pgf:devanagari:name NotoSansDevanagari-Regular
pgf:devanagari:version 1
planetiler:osm:osmosisreplicationtime 2026-12-03T04:00:00Z
```

---

## 6. Downloading & Verifying Offline Frontend Libraries

The required frontend assets (`maplibre-gl.js`, `maplibre-gl.css`, `pmtiles.js`) are already bundled inside `viewer/`. If you want to download fresh versions yourself via PowerShell (avoiding HTML redirect pitfalls from some CDNs):

```powershell
Invoke-WebRequest -Uri "https://cdn.jsdelivr.net/npm/maplibre-gl@4.7.1/dist/maplibre-gl.js" -OutFile "maplibre-gl.js"
Invoke-WebRequest -Uri "https://cdn.jsdelivr.net/npm/maplibre-gl@4.7.1/dist/maplibre-gl.css" -OutFile "maplibre-gl.css"
Invoke-WebRequest -Uri "https://cdn.jsdelivr.net/npm/pmtiles@3.2.0/dist/pmtiles.js" -OutFile "pmtiles.js"
```

Verify that the files contain actual JS/CSS rather than an HTML error page:
```powershell
Get-Content maplibre-gl.js, maplibre-gl.css, pmtiles.js -TotalCount 1
Get-ChildItem maplibre-gl.js, maplibre-gl.css, pmtiles.js | Select-Object Name, Length
```

---

## 7. True Offline Testing & Technical Requirements

### Why Double-Clicking `index.html` (`file:///`) Does Not Work
`pmtiles.js` reads only the visible map viewport using **HTTP Range Requests** (`Range: bytes=...`) instead of loading the entire `.pmtiles` file into RAM. Modern browsers block `fetch()` and Range headers over the `file://` protocol:
```text
Fetch API cannot load file:///.../viewer/england_wales_z10.pmtiles. URL scheme "file" is not supported.
```
Therefore, the `viewer/` folder **must be served over HTTP** (`http://localhost/...`) — either via WAMP/Apache/Nginx or a portable zero-install static server (e.g., `caddy file-server --listen :8080` or `npx http-server ./viewer -p 8080 --cors`). For completely server-free viewing on disk, use **QGIS 3.40+** (Method B below).

### Expected Browser Verification Outputs (`F12` DevTools)
1. Open `http://localhost/.../viewer/index.html` and press **`Ctrl + Shift + R`**.
2. In **DevTools → Console**, verify both local libraries are loaded:
   ```js
   typeof maplibregl
   // Expected output: "object"
   typeof pmtiles
   // Expected output: "object"
   ```
3. In **DevTools → Network**, confirm `england_wales_z10.pmtiles` requests return **`206 Partial Content`** (proving Range requests work).
4. **Important Browser Gotcha:** Do **not** use the DevTools Network *"Offline"* toggle to test localhost — Chrome/Edge also blocks `127.0.0.1` / `localhost` loopback traffic under that mode (`net::ERR_INTERNET_DISCONNECTED`). To run a true offline test, keep DevTools on **"No throttling"**, physically disable Wi-Fi/Ethernet, and reload with **`Ctrl + Shift + R`**.

---

## 8. Alternative Inspection Methods (Without Hosting `viewer/`)

### Method A: Inspect Tiles with `pmtiles.exe serve` + PMTiles Viewer
If you only want to inspect raw vector layers and TileJSON metadata via `go-pmtiles`:
```powershell
.\pmtiles.exe serve .\viewer --port=8080 --public-url=http://localhost:8080
```
* **TileJSON Metadata:** `http://localhost:8080/england_wales_z10.json`
* **Visual Layer Inspector (requires internet):** Open `https://protomaps.github.io/PMTiles/?url=http://localhost:8080/england_wales_z10.pmtiles`. Even if the browser logs an HTTPS→HTTP warning (`Failed to fetch`), enabling **`Background`** and **`All Layers`** in the top-right inspector panel renders all vector layers.

### Method B: QGIS Desktop GIS (Zero Web Server — Verified on QGIS 3.40+)
**QGIS 3.36 / 3.40+** reads `.pmtiles` vector archives natively from disk without any HTTP server. Note that QGIS's standard *Open File* dialog hides `.pmtiles` under its default file filter — use either of these verified methods instead:
1. **QGIS Browser Panel:** Open the **Browser** panel on the left, navigate to `viewer/`, and double-click `england_wales_z10.pmtiles` to add its vector layers (`places`, `pois`, `roads`, etc.).
2. **Drag & Drop:** Drag `england_wales_z10.pmtiles` directly from Windows Explorer / Finder onto the QGIS map canvas (or switch the *Open File* filter to `All Files (*.*)`).

---

## 9. Troubleshooting & Common Errors

| Error / Issue | Root Cause | Solution |
| :--- | :--- | :--- |
| `pmtiles : The term 'pmtiles' is not recognized` | PowerShell requires explicit relative path for local executables. | Prefix commands with `.\` (`.\pmtiles.exe ...`). |
| `invalid bbox: strconv.ParseFloat` | Missing space between `--bbox` and `--maxzoom`. | Use `--bbox=-5.75,49.90,1.80,55.85 --maxzoom=10`. |
| `PUBLIC_URL must be set for TileJSON` | `pmtiles serve` started without `--public-url`. | Add `--public-url=http://localhost:8080`. |
| `Tile not found` (e.g., `/26/39/41.mvt`) | Requesting a zoom level beyond the archive's `maxzoom`. | Open `viewer/index.html` instead of raw `.mvt` URLs; demo is capped at `z10`. |
| `Uncaught ReferenceError: pmtiles is not defined` | CDN returned an HTML page or browser cached an old response. | Run `scripts/verify-offline-libs.ps1` and hard-reload (`Ctrl + Shift + R`). |
| `net::ERR_CONNECTION_REFUSED` (`localhost:8080`) | `index.html` points to a stopped port `8080` tile server. | Use relative paths (`pmtiles://./england_wales_z10.pmtiles`) as configured in `viewer/index.html`. |
| `ERR_INTERNET_DISCONNECTED` on `localhost` | Browser DevTools "Offline" mode blocks loopback traffic. | Keep DevTools on "No throttling" and disable Wi-Fi/Ethernet instead. |
| `.pmtiles` not visible in QGIS *Open File* dialog | Default QGIS file filter hides `.pmtiles` extension. | Use the QGIS **Browser** panel (double-click), **drag & drop** onto canvas, or select `All Files (*.*)`. |

---

## License & Attribution

* Map data: © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors, via [Protomaps](https://protomaps.com/).
* Powered by [MapLibre GL JS](https://maplibre.org/) and [PMTiles](https://github.com/protomaps/PMTiles).
