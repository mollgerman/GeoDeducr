# Media to-do (researched and partly downloaded 2026-11-30)

## Status on 2026-11-30

The student approved downloads **from Wikimedia Commons only**. Done so far:

- [x] **15 city photos** are in `GeoDeducr/Assets.xcassets/<id>.imageset/` (JPEG, metadata removed, credited in `docs/CREDITS.md`). Details: section 1.
- [x] **15 raw "hello" recordings** are in `docs/media_raw/audio/` (outside the app bundle), credited in `docs/CREDITS.md` as "to convert to m4a". Details: section 2.
- [ ] **Convert the recordings to `.m4a` on the Mac:** `bash docs/media_raw/convert_audio_on_mac.sh` (not possible on the Windows PC: no converter installed). Then listen to each one and add `"hello_audio"` to `cities.json`.
- [ ] **3 sound effects** (section 3): not downloaded. Freesound needs the student's own account.
- [ ] **Tutorial video** (section 4): the student's own screen recording.
- [ ] **Credits in the app** (Settings → Acknowledgements): the 15 photo credits and the recording credits from `docs/CREDITS.md` must be shown there too (CC BY / CC BY-SA require it).
- [ ] Look at the 15 photos once in Xcode (people check, crop in the square): notes in section 5.

Sections 1–4 keep the research (candidates and alternatives). Section 6 is a note about growing from 15 to about 100 cities.

Licence filter used (PROFESSOR_RULES §4 + task brief): **CC0 / public domain / CC BY / CC BY-SA only**; no NC, no ND. Every licence and author below was read from the Wikimedia Commons API (`action=query&prop=imageinfo&iiprop=url|extmetadata`) and cross-checked against the licence template in the file page's wikitext. Freesound licences were read from each sound's own page.

Open items are collected in section 5.

---

## 1. City photos (15) → `GeoDeducr/Assets.xcassets/<id>.imageset/<id>.jpg`

The app shows the photo with `.scaledToFill()` in a small square (`RoundResultView`, 88×88 pt), so the **centre** of the picture is what the player sees. See section 5, item 3 for the wide pictures.

"People check" = what was seen in a 500 px preview of each file on 2026-11-30. Look at the full-size picture once more before committing it (rule: no recognizable people).

**Downloaded 2026-11-30 (all 15):**

| id | Pixels | Size | Licence | Metadata removed |
|---|---|---|---|---|
| `paris` | 960×1777 | 331 KB | CC BY-SA 3.0 | yes (file had none) |
| `wroclaw` | 1280×1146 | 406 KB | CC BY 3.0 | yes |
| `tokyo` | 1280×682 | 268 KB | CC BY-SA 3.0 | yes (file had none) |
| `lisbon` | 1280×1222 | 429 KB | CC BY-SA 3.0 | yes (file had none) |
| `buenos-aires` | 1280×960 | 285 KB | CC BY-SA 4.0 | yes |
| `new-york` | 1280×962 | 372 KB | CC BY-SA 4.0 | yes (file had none) |
| `cairo` | 1280×851 | 275 KB | CC BY-SA 2.0 | yes |
| `sydney` | 1280×707 | 200 KB | CC BY-SA 3.0 | yes (file had none) |
| `rio-de-janeiro` | 1280×722 | 299 KB | CC BY-SA 3.0 | yes (file had none) |
| `mumbai` | 1280×853 | 219 KB | CC BY-SA 4.0 | yes (file had none) |
| `rome` | 1280×897 | 327 KB | CC BY-SA 4.0 | yes |
| `istanbul` | 1280×854 | 325 KB | CC BY-SA 3.0 | yes (file had none) |
| `cape-town` | 1280×837 | 196 KB | CC BY 2.0 | yes |
| `mexico-city` | 1280×671 | 378 KB | CC0 | yes (file had none) |
| `seoul` | 1280×720 | 236 KB | CC BY-SA 4.0 | yes |

Total: about 4.4 MB. "File had none" = the JPEG that Wikimedia renders already had no EXIF/XMP/IPTC/comment block; the others had a small EXIF block (62–140 bytes, no GPS) that was removed. The colour profile (ICC) was kept so the colours stay right. `paris` uses the 960 px rendering because the 1280 px one is 1280×2369 px and 615 KB (target: under about 600 KB).

Where the files came from: the same paths as the "Direct image, 1280 px wide" links below, but on the host `upload.wikimedia.org` (the Commons API reports the thumbnails on `thumb.wikimedia.org`; the same path on `upload.wikimedia.org` returned the file, and only that host was used).

### `paris` → `Assets.xcassets/paris.imageset/paris.jpg`
- **Title:** Tour Eiffel Wikimedia Commons.jpg
- **Shows:** Eiffel Tower from the Champ de Mars, daytime
- **File page:** https://commons.wikimedia.org/wiki/File:Tour_Eiffel_Wikimedia_Commons.jpg
- **Direct image, 1280 px wide (use this one):** https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a8/Tour_Eiffel_Wikimedia_Commons.jpg/1280px-Tour_Eiffel_Wikimedia_Commons.jpg
- **Direct image, original (2900×5367 px, 5.3 MB):** https://upload.wikimedia.org/wikipedia/commons/a/a8/Tour_Eiffel_Wikimedia_Commons.jpg
- **Author:** Benh LIEU SONG
- **Licence:** CC BY-SA 3.0 · https://creativecommons.org/licenses/by-sa/3.0/
- **People check:** only tiny, distant figures on the lawn

### `wroclaw` → `Assets.xcassets/wroclaw.imageset/wroclaw.jpg`
- **Title:** 2017 Ratusz Staromiejski we Wrocławiu 01.jpg
- **Shows:** Old Town Hall on the Market Square
- **File page:** https://commons.wikimedia.org/wiki/File:2017_Ratusz_Staromiejski_we_Wroc%C5%82awiu_01.jpg
- **Direct image, 1280 px wide (use this one):** https://thumb.wikimedia.org/wikipedia/commons/thumb/5/52/2017_Ratusz_Staromiejski_we_Wroc%C5%82awiu_01.jpg/1280px-2017_Ratusz_Staromiejski_we_Wroc%C5%82awiu_01.jpg
- **Direct image, original (3082×2760 px, 5.5 MB):** https://upload.wikimedia.org/wikipedia/commons/5/52/2017_Ratusz_Staromiejski_we_Wroc%C5%82awiu_01.jpg
- **Author:** Jacek Halicki
- **Licence:** CC BY 3.0 · https://creativecommons.org/licenses/by/3.0
- **People check:** a few tiny, distant passers-by at the bottom edge

### `tokyo` → `Assets.xcassets/tokyo.imageset/tokyo.jpg`
- **Title:** Skyscrapers of Shinjuku 2009 January.jpg
- **Shows:** Shinjuku skyscrapers with Mount Fuji behind
- **File page:** https://commons.wikimedia.org/wiki/File:Skyscrapers_of_Shinjuku_2009_January.jpg
- **Direct image, 1280 px wide (use this one):** https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b2/Skyscrapers_of_Shinjuku_2009_January.jpg/1280px-Skyscrapers_of_Shinjuku_2009_January.jpg
- **Direct image, original (2560×1364 px, 0.8 MB):** https://upload.wikimedia.org/wikipedia/commons/b/b2/Skyscrapers_of_Shinjuku_2009_January.jpg
- **Author:** Morio
- **Licence:** CC BY-SA 3.0 · https://creativecommons.org/licenses/by-sa/3.0/
- **People check:** no people

### `lisbon` → `Assets.xcassets/lisbon.imageset/lisbon.jpg`
- **Title:** Torre Belém April 2009-4a.jpg
- **Shows:** Belém Tower on the river bank
- **File page:** https://commons.wikimedia.org/wiki/File:Torre_Bel%C3%A9m_April_2009-4a.jpg
- **Direct image, 1280 px wide (use this one):** https://thumb.wikimedia.org/wikipedia/commons/thumb/6/65/Torre_Bel%C3%A9m_April_2009-4a.jpg/1280px-Torre_Bel%C3%A9m_April_2009-4a.jpg
- **Direct image, original (5035×4805 px, 18.5 MB):** https://upload.wikimedia.org/wikipedia/commons/6/65/Torre_Bel%C3%A9m_April_2009-4a.jpg
- **Author:** Alvesgaspar
- **Licence:** CC BY-SA 3.0 · https://creativecommons.org/licenses/by-sa/3.0
- **People check:** tiny figures on the footbridge, not recognizable

### `buenos-aires` → `Assets.xcassets/buenos-aires.imageset/buenos-aires.jpg`
- **Title:** Buenos Aires Puente de la Mujer 1030985.jpg
- **Shows:** Puente de la Mujer and the Puerto Madero skyline
- **File page:** https://commons.wikimedia.org/wiki/File:Buenos_Aires_Puente_de_la_Mujer_1030985.jpg
- **Direct image, 1280 px wide (use this one):** https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8f/Buenos_Aires_Puente_de_la_Mujer_1030985.jpg/1280px-Buenos_Aires_Puente_de_la_Mujer_1030985.jpg
- **Direct image, original (4528×3396 px, 11.8 MB):** https://upload.wikimedia.org/wikipedia/commons/8/8f/Buenos_Aires_Puente_de_la_Mujer_1030985.jpg
- **Author:** Ermell (Reinhold Möller)
- **Licence:** CC BY-SA 4.0 · https://creativecommons.org/licenses/by-sa/4.0
- **People check:** no people visible

### `new-york` → `Assets.xcassets/new-york.imageset/new-york.jpg`
- **Title:** View of Empire State Building from Rockefeller Center New York City dllu.jpg
- **Shows:** Empire State Building and the Manhattan skyline at dusk
- **File page:** https://commons.wikimedia.org/wiki/File:View_of_Empire_State_Building_from_Rockefeller_Center_New_York_City_dllu.jpg
- **Direct image, 1280 px wide (use this one):** https://thumb.wikimedia.org/wikipedia/commons/thumb/0/05/View_of_Empire_State_Building_from_Rockefeller_Center_New_York_City_dllu.jpg/1280px-View_of_Empire_State_Building_from_Rockefeller_Center_New_York_City_dllu.jpg
- **Direct image, original (8207×6167 px, 16.9 MB):** https://upload.wikimedia.org/wikipedia/commons/0/05/View_of_Empire_State_Building_from_Rockefeller_Center_New_York_City_dllu.jpg
- **Author:** Dllu
- **Licence:** CC BY-SA 4.0 · https://creativecommons.org/licenses/by-sa/4.0
- **People check:** no people

### `cairo` → `Assets.xcassets/cairo.imageset/cairo.jpg`
- **Title:** All Gizah Pyramids.jpg
- **Shows:** the Giza pyramids
- **File page:** https://commons.wikimedia.org/wiki/File:All_Gizah_Pyramids.jpg
- **Direct image, 1280 px wide (use this one):** https://thumb.wikimedia.org/wikipedia/commons/thumb/a/af/All_Gizah_Pyramids.jpg/1280px-All_Gizah_Pyramids.jpg
- **Direct image, original (4372×2906 px, 6.1 MB):** https://upload.wikimedia.org/wikipedia/commons/a/af/All_Gizah_Pyramids.jpg
- **Author:** Ricardo Liberato
- **Licence:** CC BY-SA 2.0 · https://creativecommons.org/licenses/by-sa/2.0
- **People check:** a few tiny, distant figures in the sand

### `sydney` → `Assets.xcassets/sydney.imageset/sydney.jpg`
- **Title:** Sydney Opera House - Dec 2008.jpg
- **Shows:** Sydney Opera House at night, seen from the Harbour Bridge
- **File page:** https://commons.wikimedia.org/wiki/File:Sydney_Opera_House_-_Dec_2008.jpg
- **Direct image, 1280 px wide (use this one):** https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7c/Sydney_Opera_House_-_Dec_2008.jpg/1280px-Sydney_Opera_House_-_Dec_2008.jpg
- **Direct image, original (2544×1406 px, 1.3 MB):** https://upload.wikimedia.org/wikipedia/commons/7/7c/Sydney_Opera_House_-_Dec_2008.jpg
- **Author:** Diliff (David Iliff)
- **Licence:** CC BY-SA 3.0 · https://creativecommons.org/licenses/by-sa/3.0
- **People check:** no people

### `rio-de-janeiro` → `Assets.xcassets/rio-de-janeiro.imageset/rio-de-janeiro.jpg`
- **Title:** Christ on Corcovado mountain.JPG
- **Shows:** aerial view of Christ the Redeemer above the city and the bay
- **File page:** https://commons.wikimedia.org/wiki/File:Christ_on_Corcovado_mountain.JPG
- **Direct image, 1280 px wide (use this one):** https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ae/Christ_on_Corcovado_mountain.JPG/1280px-Christ_on_Corcovado_mountain.JPG
- **Direct image, original (3702×2088 px, 5.9 MB):** https://upload.wikimedia.org/wikipedia/commons/a/ae/Christ_on_Corcovado_mountain.JPG
- **Author:** Artyominc
- **Licence:** CC BY-SA 3.0 · https://creativecommons.org/licenses/by-sa/3.0
- **People check:** no people visible

### `mumbai` → `Assets.xcassets/mumbai.imageset/mumbai.jpg`
- **Title:** Gateway of India in the evening, Mumbai, India.jpg (**changed on 2026-11-30**, see below)
- **Shows:** the Gateway of India, lit up at dusk, seen from the front; the arch is in the centre of the picture, so no crop is needed
- **File page:** https://commons.wikimedia.org/wiki/File:Gateway_of_India_in_the_evening,_Mumbai,_India.jpg
- **Direct image, 1280 px wide (used):** https://upload.wikimedia.org/wikipedia/commons/thumb/d/d3/Gateway_of_India_in_the_evening%2C_Mumbai%2C_India.jpg/1280px-Gateway_of_India_in_the_evening%2C_Mumbai%2C_India.jpg
- **Direct image, original (4608×3072 px, 6.0 MB):** https://upload.wikimedia.org/wikipedia/commons/d/d3/Gateway_of_India_in_the_evening%2C_Mumbai%2C_India.jpg
- **Author:** SriSriChinmaya
- **Licence:** CC BY-SA 4.0 · https://creativecommons.org/licenses/by-sa/4.0 (Commons API: "CC BY-SA 4.0"; file page text: `{{self|cc-by-sa-4.0}}`, own work)
- **People check (1280 px file):** only the dark tops of heads of a crowd along the bottom edge, no faces
- **Replaced:** "Panoramic view of Taj Palace Hotel and Taj Tower with the iconic Gateway of India in the background.jpg" (iMahesh, CC BY-SA 4.0). In that wide picture the arch is on the right and the hotel is in the centre, so the square crop in the app would show the hotel.
- **Other pictures looked at and not used:** `Gateway of India Mumbai view.jpg` (crowd of people in front), `Gateway Of India2018.jpg` (a person in the foreground), `GatewayofIndia1.jpg` (colours changed by a filter), `Gateway of India-mumbai01.jpg` (stage lighting rigs in the picture, top of the arch only), `GatewayOfBharat.jpg` and `Gateway Of India 1111.jpg` (close-ups of one corner), `Gateway of India Port Mumbai 2.jpg` (arch at the left edge).

### `rome` → `Assets.xcassets/rome.imageset/rome.jpg`
- **Title:** Colosseo 2020.jpg
- **Shows:** the Colosseum
- **File page:** https://commons.wikimedia.org/wiki/File:Colosseo_2020.jpg
- **Direct image, 1280 px wide (use this one):** https://thumb.wikimedia.org/wikipedia/commons/thumb/d/de/Colosseo_2020.jpg/1280px-Colosseo_2020.jpg
- **Direct image, original (12051×8442 px, 69.6 MB):** https://upload.wikimedia.org/wikipedia/commons/d/de/Colosseo_2020.jpg
- **Author:** FeaturedPics
- **Licence:** CC BY-SA 4.0 · https://creativecommons.org/licenses/by-sa/4.0
- **People check:** one or two tiny figures in the foreground, not recognizable

### `istanbul` → `Assets.xcassets/istanbul.imageset/istanbul.jpg`
- **Title:** Hagia Sophia Mars 2013.jpg
- **Shows:** Hagia Sophia
- **File page:** https://commons.wikimedia.org/wiki/File:Hagia_Sophia_Mars_2013.jpg
- **Direct image, 1280 px wide (use this one):** https://thumb.wikimedia.org/wikipedia/commons/thumb/2/22/Hagia_Sophia_Mars_2013.jpg/1280px-Hagia_Sophia_Mars_2013.jpg
- **Direct image, original (5514×3681 px, 5.3 MB):** https://upload.wikimedia.org/wikipedia/commons/2/22/Hagia_Sophia_Mars_2013.jpg
- **Author:** Arild Vågen
- **Licence:** CC BY-SA 3.0 · https://creativecommons.org/licenses/by-sa/3.0
- **People check:** no people visible

### `cape-town` → `Assets.xcassets/cape-town.imageset/cape-town.jpg`
- **Title:** Table Mountain DanieVDM.jpg
- **Shows:** Table Mountain seen from Bloubergstrand beach
- **File page:** https://commons.wikimedia.org/wiki/File:Table_Mountain_DanieVDM.jpg
- **Direct image, 1280 px wide (use this one):** https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dc/Table_Mountain_DanieVDM.jpg/1280px-Table_Mountain_DanieVDM.jpg
- **Direct image, original (2048×1340 px, 0.3 MB):** https://upload.wikimedia.org/wikipedia/commons/d/dc/Table_Mountain_DanieVDM.jpg
- **Author:** Danie van der Merwe
- **Licence:** CC BY 2.0 · https://creativecommons.org/licenses/by/2.0
- **People check:** two tiny walkers on the beach, not recognizable

### `mexico-city` → `Assets.xcassets/mexico-city.imageset/mexico-city.jpg`
- **Title:** Sobrevuelos CDMX HJ2A4913 (25514321687) (cropped).jpg
- **Shows:** aerial view of the centre with Torre Latinoamericana and Palacio de Bellas Artes
- **File page:** https://commons.wikimedia.org/wiki/File:Sobrevuelos_CDMX_HJ2A4913_(25514321687)_(cropped).jpg
- **Direct image, 1280 px wide (use this one):** https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4f/Sobrevuelos_CDMX_HJ2A4913_%2825514321687%29_%28cropped%29.jpg/1280px-Sobrevuelos_CDMX_HJ2A4913_%2825514321687%29_%28cropped%29.jpg
- **Direct image, original (6405×3358 px, 20.9 MB):** https://upload.wikimedia.org/wikipedia/commons/4/4f/Sobrevuelos_CDMX_HJ2A4913_%2825514321687%29_%28cropped%29.jpg
- **Author:** Gobierno CDMX (Mexico City government, via Flickr)
- **Licence:** CC0 · https://creativecommons.org/publicdomain/zero/1.0/
- **People check:** no people

### `seoul` → `Assets.xcassets/seoul.imageset/seoul.jpg`
- **Title:** Front view of the Imperial Throne Hall Geunjeongjeon at Gyeongbokgung Palace with blue sky in Seoul.jpg
- **Shows:** Geunjeongjeon throne hall, Gyeongbokgung Palace
- **File page:** https://commons.wikimedia.org/wiki/File:Front_view_of_the_Imperial_Throne_Hall_Geunjeongjeon_at_Gyeongbokgung_Palace_with_blue_sky_in_Seoul.jpg
- **Direct image, 1280 px wide (use this one):** https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a4/Front_view_of_the_Imperial_Throne_Hall_Geunjeongjeon_at_Gyeongbokgung_Palace_with_blue_sky_in_Seoul.jpg/1280px-Front_view_of_the_Imperial_Throne_Hall_Geunjeongjeon_at_Gyeongbokgung_Palace_with_blue_sky_in_Seoul.jpg
- **Direct image, original (6402×3601 px, 9.1 MB):** https://upload.wikimedia.org/wikipedia/commons/a/a4/Front_view_of_the_Imperial_Throne_Hall_Geunjeongjeon_at_Gyeongbokgung_Palace_with_blue_sky_in_Seoul.jpg
- **Author:** Basile Morin
- **Licence:** CC BY-SA 4.0 · https://creativecommons.org/licenses/by-sa/4.0
- **People check:** no people

### How the 15 photos were added (done 2026-11-30)

No image tool is installed on the Windows PC, so nothing was resized or re-saved locally:

1. **Download** of the JPEG that Wikimedia renders at 1280 px width (960 px for `paris`), one file after the other, with a pause between them.
2. **Metadata:** a small Python script (standard library only) copied each JPEG and left out the EXIF/XMP block (APP1), the IPTC block (APP13) and comments (COM). Everything else was copied byte for byte, so the picture itself was not recompressed. Checked afterwards for every file: starts with `FF D8`, ends with `FF D9`, same pixel size, and the texts `Exif`, `http://ns.adobe.com/xap` and `Photoshop 3.0` do not appear.
3. **Asset catalog:** one folder `<id>.imageset` per city with the JPEG and this `Contents.json` (the form Xcode writes when you drag one picture into a new image set: the picture sits in the 1x slot, 2x and 3x stay empty):

```json
{
  "images" : [
    {
      "filename" : "paris.jpg",
      "idiom" : "universal",
      "scale" : "1x"
    },
    {
      "idiom" : "universal",
      "scale" : "2x"
    },
    {
      "idiom" : "universal",
      "scale" : "3x"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
```

Why not the shorter form with a single entry and no `"scale"`: Apple's Asset Catalog Format Reference (Image Set Type) says an entry without `scale` is for any display scale and should point to a `.pdf` file. Our files are JPEGs, so they use the 1x slot.

The project uses Xcode's synchronized folders, so the new image sets should appear in Xcode by themselves. Not yet checked in Xcode (no Mac here).

The commands below are the earlier plan for doing the same by hand with ffmpeg/exiftool. They are kept for the next photos:

```sh
# 1. download (Wikimedia asks for a User-Agent that names the client)
curl -L -A "GeoDeducr-student-project/1.0" -o paris_src.jpg "<direct image URL from the list>"

# 2. resize to max. 1200 px wide, JPEG quality about 80
ffmpeg -i paris_src.jpg -vf "scale='min(1200,iw)':-2" -q:v 4 paris.jpg
#    (on the Mac instead: sips -Z 1200 -s format jpeg -s formatOptions 80 paris_src.jpg --out paris.jpg)

# 3. remove all metadata, including GPS (PROFESSOR_RULES §4)
exiftool -all= -overwrite_original paris.jpg
exiftool paris.jpg        # check: only file-system fields are left
```

The asset name must equal the city `id` (`photo` in `cities.json`), hyphens included: `buenos-aires`, `new-york`, `rio-de-janeiro`, `cape-town`, `mexico-city`.

CC BY and CC BY-SA need, in `docs/CREDITS.md` and on the in-app Acknowledgements screen: title, author, link to the file page, licence name + licence link, and a note that the picture was resized.

---

## 2. "Hello" recordings → `GeoDeducr/Resources/Audio/hello_<id>.m4a`

All from Wikimedia Commons (files starting with `LL-` come from the Lingua Libre project). Add `"hello_audio": "hello_<id>"` to a city in `cities.json` **only when its file is in the repo** (the Swift model has `helloAudio: String?`, so cities without the key still decode). `SoundPlayer.play(fileNamed:)` accepts the value with or without `.m4a`.

**Downloaded 2026-11-30 into `docs/media_raw/audio/` (raw, still to convert):**

| City | Raw file | Word | Chosen recording | Licence | Note |
|---|---|---|---|---|---|
| paris | `hello_paris.wav` | bonjour | VIGNERON (first choice) | CC BY 4.0 | |
| wroclaw | `hello_wroclaw.mp3` | dzień dobry | Borys Kozielski (first choice) | CC BY 4.0 | MP3 version made by Wikimedia (original is `.oga`; no `.wav` recording of this phrase found) |
| tokyo | `hello_tokyo.wav` | こんにちは | Fukujinzuke (first choice) | CC BY 4.0 | |
| lisbon | `hello_lisbon.wav` | olá | Santamarcanda (first choice) | CC BY-SA 4.0 | |
| buenos-aires | `hello_buenos-aires.wav` | hola | CaroEspinoza (first choice) | CC0 | speaker's country not stated |
| mexico-city | `hello_mexico-city.wav` | hola | CaroEspinoza (same recording) | CC0 | copy of the Buenos Aires file |
| new-york | `hello_new-york.wav` | hello | Grendelkhan (the `.wav` alternative) | CC0 | accent not stated on the file page. The first choice `En-us-hello.ogg` (US accent, public domain) is Ogg; if it is preferred, take Wikimedia's MP3 version of it |
| cairo | `hello_cairo.mp3` | السلام عليكم | TwoThirty, `Ar-السلام عليكم.oga` (first choice) | CC BY-SA 3.0 | MP3 version made by Wikimedia; not stated to be Egyptian Arabic |
| sydney | `hello_sydney.mp3` | g'day | Commander Keane (first choice) | CC BY-SA 4.0 | MP3 version made by Wikimedia |
| rio-de-janeiro | `hello_rio-de-janeiro.wav` | olá | Juliano P. Junho (first choice) | CC BY-SA 4.0 | Brazilian accent not confirmed: listen first |
| mumbai | `hello_mumbai.wav` | नमस्ते | QueerEcofeminist (first choice, Hindi) | CC BY-SA 4.0 | |
| rome | `hello_rome.wav` | ciao | XANA000 | CC0 | "ciao" because no "buongiorno" recording was found |
| istanbul | `hello_istanbul.wav` | merhaba | ToprakM (first choice) | CC BY 4.0 | |
| cape-town | `hello_cape-town.wav` | hallo | Oesjaar (Afrikaans) | CC BY-SA 4.0 | "hallo" because no "goeie dag" recording was found |
| seoul | `hello_seoul.mp3` | 안녕하세요 | Gaillon27 (first choice) | CC BY-SA 4.0 | MP3 version made by Wikimedia: the download of the original `.wav` was refused (HTTP 429, too many requests), also on a second try some minutes later |

All 15 cities have a file; no language was skipped. The `.wav` files are 16-bit mono, 44.1 or 48 kHz, 0.8–1.3 s long, and contain no metadata blocks. The `.mp3` files are 64 kbit/s, 44.1 kHz and contain only an encoder tag ("Lavf…").

"MP3 version made by Wikimedia": Commons keeps its own MP3 copy of every audio file at `https://upload.wikimedia.org/wikipedia/commons/transcoded/<x>/<xy>/<File>/<File>.mp3`. It was used where the original is Ogg Vorbis, which the Mac converter (`afconvert`) cannot read. Going MP3 → AAC compresses the sound twice; for a one-second spoken word this should not be audible, but listen to the result.

Nobody has listened to these recordings yet (no audio check is possible from the script side). **Listen to each one on the Mac before using it.**

- **paris** – French, "bonjour"
  - File page: https://commons.wikimedia.org/wiki/File:LL-Q150_(fra)-VIGNERON-bonjour.wav
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/1/18/LL-Q150_%28fra%29-VIGNERON-bonjour.wav
  - Speaker / author: VIGNERON · Licence: CC BY 4.0 · https://creativecommons.org/licenses/by/4.0
- **wroclaw** – Polish, "dzień dobry"
  - File page: https://commons.wikimedia.org/wiki/File:Pl-dzie%C5%84_dobry-3.oga
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/f/f0/Pl-dzie%C5%84_dobry-3.oga
  - Speaker / author: Borys Kozielski · Licence: CC BY 4.0 · https://creativecommons.org/licenses/by/4.0
- **wroclaw (alternative)** – Polish, "dzień dobry"
  - File page: https://commons.wikimedia.org/wiki/File:Pl-dzie%C5%84_dobry-2.ogg
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/b/b8/Pl-dzie%C5%84_dobry-2.ogg
  - Speaker / author: Julo · Licence: Public domain · no licence URL (public-domain dedication by the author, see file page) · Note: released to the public domain by the author
- **tokyo** – Japanese, "こんにちは (konnichiwa)"
  - File page: https://commons.wikimedia.org/wiki/File:LL-Q5287_(jpn)-Fukujinzuke-%E3%81%93%E3%82%93%E3%81%AB%E3%81%A1%E3%81%AF.wav
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/a/a1/LL-Q5287_%28jpn%29-Fukujinzuke-%E3%81%93%E3%82%93%E3%81%AB%E3%81%A1%E3%81%AF.wav
  - Speaker / author: Fukujinzuke · Licence: CC BY 4.0 · https://creativecommons.org/licenses/by/4.0
- **tokyo (alternative)** – Japanese, "konnichiwa"
  - File page: https://commons.wikimedia.org/wiki/File:Ja-konnichiwa.ogg
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/d/db/Ja-konnichiwa.ogg
  - Speaker / author: Spesco · Licence: CC BY-SA 4.0 · https://creativecommons.org/licenses/by-sa/4.0
- **lisbon** – Portuguese (European), "olá"
  - File page: https://commons.wikimedia.org/wiki/File:LL-Q5146_(por)-Santamarcanda-ol%C3%A1.wav
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/0/0b/LL-Q5146_%28por%29-Santamarcanda-ol%C3%A1.wav
  - Speaker / author: Santamarcanda · Licence: CC BY-SA 4.0 · https://creativecommons.org/licenses/by-sa/4.0 · Note: categorised on Commons as European Portuguese
- **lisbon (alternative)** – Portuguese, "olá"
  - File page: https://commons.wikimedia.org/wiki/File:Pt-ol%C3%A1.oga
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/5/50/Pt-ol%C3%A1.oga
  - Speaker / author: Memie · Licence: CC BY-SA 3.0 · https://creativecommons.org/licenses/by-sa/3.0 · Note: accent not stated
- **rio-de-janeiro** – Portuguese, "olá"
  - File page: https://commons.wikimedia.org/wiki/File:LL-Q5146_(por)-Juliano_P._Junho_(Jjunho)-ol%C3%A1.wav
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/e/e5/LL-Q5146_%28por%29-Juliano_P._Junho_%28Jjunho%29-ol%C3%A1.wav
  - Speaker / author: Juliano P. Junho (Jjunho) · Licence: CC BY-SA 4.0 · https://creativecommons.org/licenses/by-sa/4.0 · Note: Brazilian accent NOT confirmed on the file page, listen first
- **rio-de-janeiro (alternative)** – Portuguese, "olá"
  - File page: https://commons.wikimedia.org/wiki/File:LL-Q5146_(por)-Nelson_Ricardo_2500-ol%C3%A1.wav
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/7/79/LL-Q5146_%28por%29-Nelson_Ricardo_2500-ol%C3%A1.wav
  - Speaker / author: Nelson Ricardo 2500 · Licence: CC BY-SA 4.0 · https://creativecommons.org/licenses/by-sa/4.0 · Note: accent not stated
- **buenos-aires, mexico-city** – Spanish, "hola"
  - File page: https://commons.wikimedia.org/wiki/File:LL-Q1321_(spa)-CaroEspinoza-HOLA.wav
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/b/be/LL-Q1321_%28spa%29-CaroEspinoza-HOLA.wav
  - Speaker / author: CaroEspinoza · Licence: CC0 · https://creativecommons.org/publicdomain/zero/1.0/ · Note: speaker's country not stated; one file can serve both cities (save it under both names)
- **buenos-aires, mexico-city (alternative)** – Spanish, "hola"
  - File page: https://commons.wikimedia.org/wiki/File:LL-Q1321_(spa)-Nicolas_Lopez_de_Silanes_WMFr-hola.wav
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/4/45/LL-Q1321_%28spa%29-Nicolas_Lopez_de_Silanes_WMFr-hola.wav
  - Speaker / author: Nicolas Lopez de Silanes WMFr · Licence: CC BY-SA 4.0 · https://creativecommons.org/licenses/by-sa/4.0 · Note: speaker's country not stated
- **new-york** – English (US), "hello"
  - File page: https://commons.wikimedia.org/wiki/File:En-us-hello.ogg
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/5/52/En-us-hello.ogg
  - Speaker / author: Dvortygirl · Licence: Public domain · no licence URL (public-domain dedication by the author, see file page) · Note: released to the public domain by the author (PD-self)
- **new-york (alternative)** – English, "hello"
  - File page: https://commons.wikimedia.org/wiki/File:LL-Q1860_(eng)-Grendelkhan-hello.wav
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/e/e0/LL-Q1860_%28eng%29-Grendelkhan-hello.wav
  - Speaker / author: Grendelkhan · Licence: CC0 · https://creativecommons.org/publicdomain/zero/1.0/ · Note: accent not stated
- **sydney** – English (Australian), "g'day"
  - File page: https://commons.wikimedia.org/wiki/File:En-au-g%27day.ogg
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/c/c3/En-au-g%27day.ogg
  - Speaker / author: Commander Keane · Licence: CC BY-SA 4.0 · https://creativecommons.org/licenses/by-sa/4.0 · Note: described as male, Australian accent
- **cairo** – Arabic, "السلام عليكم (as-salamu alaykum)"
  - File page: https://commons.wikimedia.org/wiki/File:Ar-%D8%A7%D9%84%D8%B3%D9%84%D8%A7%D9%85_%D8%B9%D9%84%D9%8A%D9%83%D9%85.oga
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/6/6b/Ar-%D8%A7%D9%84%D8%B3%D9%84%D8%A7%D9%85_%D8%B9%D9%84%D9%8A%D9%83%D9%85.oga
  - Speaker / author: TwoThirty (English Wikibooks) · Licence: CC BY-SA 3.0 · https://creativecommons.org/licenses/by-sa/3.0 · Note: not stated to be Egyptian Arabic
- **cairo (alternative)** – Arabic, "السلام عليكم"
  - File page: https://commons.wikimedia.org/wiki/File:%D8%A7%D9%84%D8%B3%D9%84%D8%A7%D9%85_%D8%B9%D9%84%D9%8A%D9%83%D9%85.ogg
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/0/07/%D8%A7%D9%84%D8%B3%D9%84%D8%A7%D9%85_%D8%B9%D9%84%D9%8A%D9%83%D9%85.ogg
  - Speaker / author: TwoThirty (English Wikibooks) · Licence: Public domain · no licence URL (public-domain dedication by the author, see file page) · Note: released to the public domain by the author
- **mumbai** – Hindi, "नमस्ते (namaste)"
  - File page: https://commons.wikimedia.org/wiki/File:LL-Q1568_(hin)-QueerEcofeminist-%E0%A4%A8%E0%A4%AE%E0%A4%B8%E0%A5%8D%E0%A4%A4%E0%A5%87.wav
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/c/c7/LL-Q1568_%28hin%29-QueerEcofeminist-%E0%A4%A8%E0%A4%AE%E0%A4%B8%E0%A5%8D%E0%A4%A4%E0%A5%87.wav
  - Speaker / author: QueerEcofeminist · Licence: CC BY-SA 4.0 · https://creativecommons.org/licenses/by-sa/4.0
- **mumbai (alternative)** – Marathi, "नमस्कार (namaskar)"
  - File page: https://commons.wikimedia.org/wiki/File:LL-Q1571_(mar)-Manjusha_Gore-%E0%A4%A8%E0%A4%AE%E0%A4%B8%E0%A5%8D%E0%A4%95%E0%A4%BE%E0%A4%B0.wav
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/2/22/LL-Q1571_%28mar%29-Manjusha_Gore-%E0%A4%A8%E0%A4%AE%E0%A4%B8%E0%A5%8D%E0%A4%95%E0%A4%BE%E0%A4%B0.wav
  - Speaker / author: Manjusha Gore · Licence: CC BY-SA 4.0 · https://creativecommons.org/licenses/by-sa/4.0 · Note: Marathi is the local language
- **rome** – Italian, "ciao"
  - File page: https://commons.wikimedia.org/wiki/File:LL-Q652_(ita)-XANA000-ciao.wav
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/9/9c/LL-Q652_%28ita%29-XANA000-ciao.wav
  - Speaker / author: XANA000 · Licence: CC0 · https://creativecommons.org/publicdomain/zero/1.0/
- **rome (alternative)** – Italian, "ciao"
  - File page: https://commons.wikimedia.org/wiki/File:It-ciao.ogg
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/3/37/It-ciao.ogg
  - Speaker / author: Fibonacci · Licence: CC BY-SA 3.0 · https://creativecommons.org/licenses/by-sa/3.0 · Note: author named in the page text, not in the API metadata
- **istanbul** – Turkish, "merhaba"
  - File page: https://commons.wikimedia.org/wiki/File:LL-Q256_(tur)-ToprakM-merhaba.wav
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/0/05/LL-Q256_%28tur%29-ToprakM-merhaba.wav
  - Speaker / author: ToprakM · Licence: CC BY 4.0 · https://creativecommons.org/licenses/by/4.0
- **cape-town** – Afrikaans, "hallo"
  - File page: https://commons.wikimedia.org/wiki/File:LL-Q14196_(afr)-Oesjaar-hallo.wav
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/d/de/LL-Q14196_%28afr%29-Oesjaar-hallo.wav
  - Speaker / author: Oesjaar · Licence: CC BY-SA 4.0 · https://creativecommons.org/licenses/by-sa/4.0 · Note: the clue text says "Goeie dag"; no recording of that phrase was found
- **seoul** – Korean, "안녕하세요 (annyeonghaseyo)"
  - File page: https://commons.wikimedia.org/wiki/File:LL-Q9176_(kor)-Gaillon27-%EC%95%88%EB%85%95%ED%95%98%EC%84%B8%EC%9A%94.wav
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/1/18/LL-Q9176_%28kor%29-Gaillon27-%EC%95%88%EB%85%95%ED%95%98%EC%84%B8%EC%9A%94.wav
  - Speaker / author: Gaillon27 · Licence: CC BY-SA 4.0 · https://creativecommons.org/licenses/by-sa/4.0
- **seoul (alternative)** – Korean, "안녕하세요"
  - File page: https://commons.wikimedia.org/wiki/File:%EC%95%88%EB%85%95%ED%95%98%EC%84%B8%EC%9A%94.ogg
  - Direct file: https://upload.wikimedia.org/wikipedia/commons/f/fb/%EC%95%88%EB%85%95%ED%95%98%EC%84%B8%EC%9A%94.ogg
  - Speaker / author: HappyMidnight · Licence: CC BY-SA 4.0 · https://creativecommons.org/licenses/by-sa/4.0

**Convert on the Mac** (PROFESSOR_RULES §4: final audio = AAC `.m4a`):

```sh
bash docs/media_raw/convert_audio_on_mac.sh
```

The script runs `afconvert -f m4af -d aac -c 1 -b 64000 <in> <out>` (AAC in an `.m4a` file, mono, 64 kbit/s) for every file and writes `GeoDeducr/Resources/Audio/hello_<id>.m4a`. `afconvert` is part of macOS. The flags were checked against a copy of the afconvert option list (https://ss64.com/mac/afconvert.html), **not against a real Mac**: compare with `afconvert -h` on the lab Mac. That list names no option for removing tags; the raw files have none worth removing (see above), and `afinfo <file>.m4a` shows what ended up in the result.

Earlier plan with ffmpeg (works on any computer that has ffmpeg):

```sh
curl -L -A "GeoDeducr-student-project/1.0" -o hello_paris_src.wav "<direct file URL>"
ffmpeg -i hello_paris_src.wav -vn -map_metadata -1 -ac 1 -c:a aac -b:a 96k hello_paris.m4a
exiftool -all= -overwrite_original hello_paris.m4a
```

---

## 3. Sound effects (3, all CC0) → `GeoDeducr/Resources/Audio/`

Source: Freesound (on the lecturer's list, "check each sound"). Each page below was opened on 2026-11-30 and shows **Creative Commons 0** (https://creativecommons.org/publicdomain/zero/1.0/). Downloading from Freesound needs a free account.

**Status: not downloaded.** The download approval of 2026-11-30 covers Wikimedia Commons only, and Freesound needs the student's own account (the student creates it and downloads the files).

**Epidemic Sound:** the student wants to check Epidemic Sound for the sound effects. Before using it, check (1) that its licence allows bundling the audio files inside an app (questions to answer from its terms: does it cover apps or only videos and streams, and what happens to the app when the subscription ends), and (2) that it is acceptable under the lecturer's W3 rules: Epidemic Sound is not on the lecturer's list of sources (PROFESSOR_RULES §4), so ask the lecturer first. Its licence terms were not read for this note.

| Target file | Sound | Author | Page | Length / format | Licence |
|---|---|---|---|---|---|
| `pin_drop.m4a` | Cartoon Pop (Clean) | unfa | https://freesound.org/people/unfa/sounds/245645/ | 0.17 s, FLAC | CC0 1.0 |
| `clue_reveal.m4a` | Whoosh | qubodup | https://freesound.org/people/qubodup/sounds/60013/ | 0.43 s, FLAC | CC0 1.0 |
| `round_result.m4a` | success 1 | Leszek_Szary | https://freesound.org/people/Leszek_Szary/sounds/171671/ | 3.3 s, WAV | CC0 1.0 |
| `round_result.m4a` (alternative) | Success Fanfare Trumpets.mp3 | FunWithSound | https://freesound.org/people/FunWithSound/sounds/456966/ | 4.4 s, MP3 | CC0 1.0 |

CC0 needs no credit, but the course rule still wants a `docs/CREDITS.md` row (title, author, link, licence, date) for each file.

```sh
ffmpeg -i <downloaded pop file>.flac     -vn -map_metadata -1 -c:a aac -b:a 128k pin_drop.m4a
ffmpeg -i <downloaded whoosh file>.flac  -vn -map_metadata -1 -c:a aac -b:a 128k clue_reveal.m4a
ffmpeg -i <downloaded success file>.wav  -vn -map_metadata -1 -c:a aac -b:a 128k round_result.m4a
exiftool -all= -overwrite_original pin_drop.m4a clue_reveal.m4a round_result.m4a
```

The names match the `SoundEffect` enum agreed in `docs/HANDOFF.md` §7 (`pin_drop`, `clue_reveal`, `round_result`).

---

## 4. Tutorial video → `GeoDeducr/Resources/tutorial.mp4`

**Status: open.** Own screen recording (OBS or the Simulator), so no licence research is needed. Conversion command from PROFESSOR_RULES §4, plus `-map_metadata -1` to drop metadata:

```sh
ffmpeg -i in.mov -map_metadata -1 -c:v libx265 -crf 28 -tag:v hvc1 -c:a aac tutorial.mp4
```

---

## 5. Open items and things to decide

1. **Downloads:** done on 2026-11-30 for Wikimedia Commons (15 photos, 15 raw recordings). Still open: converting the recordings on the Mac, the sound effects, the video.
2. **`paris` licence wording (done in CREDITS.md).** The Commons API reports "Public domain" for this file because the page carries a public-domain tag for the tower itself. The photograph is licensed by its author as **CC BY-SA 3.0** (`{{self|cc-by-sa-3.0}}` in the page text). It is credited as CC BY-SA 3.0.
3. **Pictures in a square crop: look at them in Xcode.** `tokyo`, `sydney`, `rio-de-janeiro` and `mexico-city` are wide (about 16:9 or wider) with the landmark near the centre. `mumbai` was replaced by a picture with the arch in the centre. **`paris` is tall (960×1777):** the centre square shows the middle of the tower without its top and its base. If that looks wrong in `RoundResultView`, the view can align the picture to the top, or a less tall Eiffel Tower photo can be chosen.
4. **`mumbai` alternatives rejected.** The single shots of the Gateway of India by A.Savin (`File:Mumbai 03-2016 30 Gateway of India.jpg`) are under the Free Art License, which is not on the allowed list. `File:Gateway Of India.jpg` (Joe Ravi, CC BY-SA 3.0) is allowed but has a crowd in front of the arch. The picture now used is described in section 1.
5. **`buenos-aires` alternative rejected.** `File:Parte superior del Obelisco de Buenos Aires.jpg` (CC BY-SA 4.0) shows an advertising screen with a person's face, so the bridge photo was chosen.
6. **`sydney` credit line (done in CREDITS.md).** The uploader Diliff is David Iliff. His licensing note (https://commons.wikimedia.org/wiki/User:Diliff/Licensing) suggests this credit: "Photo by DAVID ILIFF. License: https://creativecommons.org/licenses/by-sa/3.0/". The note also asks for the credit to be placed near the picture if possible, so use exactly this wording on the Acknowledgements screen.
7. **`rome` (done):** the original is 69.6 MB (12051×8442 px). The 1280 px rendering (327 KB) was used.
8. **Greetings not found on Commons** (searched 2026-11-30): Italian "buongiorno" (only "ciao"), Afrikaans "goeie dag" (only "hallo", "goeie môre", "goeie middag"), Xhosa "molo". Options: use the recordings listed, record them yourself (own recording is the lecturer's preferred source), or leave `hello_audio` out for that city.
9. **Accents not confirmed:** the Spanish "hola" files (for Argentina and Mexico), the Portuguese "olá" files for Rio and the Arabic greeting for Cairo do not state the speaker's country. Listen before using.
10. **Font licence files.** Both font licences ask that the licence text travels with the font: put `OFL.txt` (Nunito) and `LICENSE.txt` (Luckiest Guy, Apache 2.0) from https://github.com/google/fonts (`ofl/nunito/`, `apache/luckiestguy/`) next to the `.ttf` files or show the texts on the Acknowledgements screen. The "Downloaded" date of the fonts in `docs/CREDITS.md` is still empty.

11. **People in the photos (seen in the 1280 px files on 2026-11-30).** `wroclaw` (a few passers-by at the bottom, one child), `lisbon` (about nine people on the footbridge), `rome` (three people sitting in the foreground), `paris` (visitors far away under the tower) and `mumbai` (tops of heads at the bottom edge) contain people. They are 30–60 px tall in the file, so a face is only a few pixels: not recognizable. The other pictures were checked at 500 px only. The student should look once more in Xcode (rule: no recognizable people).
12. **Wikimedia limits automatic downloads.** With a client name that has no contact address, some requests were refused with HTTP 429 ("too many requests"): original files and thumbnails in sizes that are not prepared in advance. The standard thumbnail widths (500, 960, 1280 px) and the MP3 versions worked. For more downloads: one file at a time with pauses, or download by hand in the browser.
13. **`hello_audio` is not in `cities.json` yet.** Add it per city only after the `.m4a` file exists and was listened to (the app shows the "Hear hello" button only when the key is there).

### CREDITS.md row template (for the next photos)

```
| `Assets.xcassets/paris.imageset/paris.jpg` | Tour Eiffel Wikimedia Commons | Benh LIEU SONG | https://commons.wikimedia.org/wiki/File:Tour_Eiffel_Wikimedia_Commons.jpg | CC BY-SA 3.0 (https://creativecommons.org/licenses/by-sa/3.0/); resized by Wikimedia to 1280 px, metadata removed | 2026-MM-DD |
```

---

## 6. Research note: from 15 to about 100 cities (facts only, nothing downloaded)

The Module 1 design promised "about 100 cities" with a photo each. The app has 15. This note is about the **photos** only; every new city also needs its entry in `cities.json` (coordinates, time zone, checked facts), which is a separate and larger job.

### Is Wikimedia Commons realistic for about 100 city photos?

Yes, with the same manual check per photo. What today's work showed:

- **15 of 15 cities** got a usable landmark photo from Commons under an allowed licence (1× CC0, 2× CC BY, 12× CC BY-SA). One first choice had to be replaced (`mumbai`), and two candidates were rejected earlier for people or advertising (section 5, items 4 and 5).
- **Not every Commons file is on the lecturer's list.** Commons accepts only free licences (its own policy, `Commons:Licensing`; not re-read today), so NC and ND files should not be there. But it also holds files under the **Free Art License** or **GFDL only**, which are not CC0 / CC BY / CC BY-SA (example found today: A.Savin's Gateway of India photos). The licence must be read for every file.
- **The API licence field can be wrong for our purpose.** For `paris` it says "Public domain" (the tower), while the photo is CC BY-SA 3.0. So: read the API field **and** the licence box on the file page.
- **What a reuser must do** (Commons page "Reusing content outside Wikimedia", read 2026-11-30): follow the licence of each file; where it requires credit, credit the creator (not the uploader), name or link the licence, and for share-alike licences keep changed versions under the same licence. The page also warns that other rights can apply besides copyright, for example for pictures of people, and that Wikimedia gives no guarantee about the copyright status of a file.
- **CC BY-SA in an app** (deed https://creativecommons.org/licenses/by-sa/4.0/deed.en, read 2026-11-30): give credit, link the licence, say if the picture was changed; the same-licence rule applies when the material is remixed, transformed or built upon. The deed does not say whether a resized photo shown inside an app counts as that. CC0 and CC BY photos do not have the same-licence condition. In every case the credit has to be in CREDITS.md and on the Acknowledgements screen.
- **Download limits:** see section 5, item 12. 100 standard-size thumbnails, one at a time, are fine; fast bulk downloading is not.
- **App size:** the 15 photos are about 4.4 MB (about 300 KB each at 1280 px). 100 photos would be about 30 MB at 1280 px. The photo is shown in an 88×88 pt square (264 px on a 3x iPhone), so 960 px or even 500 px renderings would be enough there and would cut this to roughly a half or less (estimate from `paris`: 615 KB at 1280 px, 339 KB at 960 px).

### Other sources on the lecturer's list (PROFESSOR_RULES §4)

Licence pages read on 2026-11-30. The conditions are given in our own words; open the link for the exact text. None of these three stock sites uses Creative Commons: each has its own licence. The lecturer's rules still apply to all of them: a CREDITS.md row (title, author, link, licence, date) even where the licence asks for no credit, and no recognizable people.

| Source | Licence page | What it allows | Key conditions |
|---|---|---|---|
| **Unsplash** | https://unsplash.com/license | Free download and use, commercial and non-commercial; copying, changing and distributing allowed; credit not required (appreciated) | Photos may not be sold without significant changes. The photos may not be collected to build a similar or competing service. The page does not mention apps by name, and says nothing about people or trademarks in the photo |
| **Pexels** | https://www.pexels.com/license/ | Free use; changing allowed; credit not required; "app" is named as an allowed use | No selling of unchanged copies. Identifiable people may not be shown in a bad light or offensively. No suggestion that people or brands in the photo endorse the product. No redistribution on other stock-photo or wallpaper platforms |
| **Pixabay** | https://pixabay.com/service/license-summary/ (summary; only the full Content License is binding and it was not read) | Use without credit; changing and adapting allowed | Content may not be sold or distributed "standalone", that is, with no creative effort added. No immoral or illegal use, especially with recognizable people. Content with recognizable trademarks or brands may not be used commercially. The summary does not mention apps |
| **NASA** | https://www.nasa.gov/nasa-brand-center/images-and-media/ | NASA's own material is generally not under copyright in the United States | Name NASA as the source. No suggestion that NASA endorses the app. The NASA logos are not free to use. Material from other owners on NASA sites keeps their copyright. Useful only for city pictures from space (for example night views from the ISS), not for landmark photos |
| **Openverse** | https://openverse.org (its own pages refused automatic reading on 2026-11-30, HTTP 403) | A **search engine** for openly licensed media (project description on https://github.com/WordPress/openverse). Wikipedia describes it as searching Creative Commons and public-domain content from more than 45 sources, including Wikimedia Commons and Flickr | Not a licence of its own: each result has the licence of its source, which can include NC or ND. Check the licence on the source page of every picture. **Not verified today:** which filters it offers (licence type, commercial use, changes allowed) |

Points that matter for this app:

- Pexels and Pixabay forbid selling or distributing unchanged copies. The pages read do not say whether an unchanged photo shown inside an app counts as that, in particular if the app were sold. Open question before any App Store release.
- Unsplash, Pexels and Pixabay photos have no fixed "author + licence version" record like a Commons file page. Save the photo page link and the download date in CREDITS.md, because their licences can change.
- Whether a free student app is "commercial" is not defined on the NASA page.

### Rough effort for 85 more photos (estimate, not measured)

- By hand, as done today for one replacement (`mumbai`): search, look at 5–10 candidates for a centred landmark and people, read the licence twice (API + file page), download, strip metadata, image set, CREDITS row: about **10–15 minutes per city → 14–21 hours**.
- With scripts like the ones used today (licence fields from the Commons API, download of the standard thumbnail, metadata removal, `Contents.json`, CREDITS row; they were temporary helper scripts and are not in the repo), the manual part is choosing the picture and the people check: about **5 minutes per city → about 7 hours**, plus the wait between downloads.
- Not included: the `cities.json` content for 85 cities, the "hello" recordings (two of the first 15 cities had no recording of the exact greeting on Commons: Rome and Cape Town), and showing 100 credits on the Acknowledgements screen.
