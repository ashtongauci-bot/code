# Weekly website update: instructions for Claude

This repo is the website for Integrity Inspecting Engineers (iiengineer.com), a dilapidation
report business run by a Chartered Professional Engineer (CPEng, NER). It covers Wollongong /
the Illawarra / Shoalhaven and all of Greater Sydney equally. Phone 0450 787 971.
The site offers **dilapidation inspections only** (pre- and post-construction). Do not add
other services.

Netlify deploys the `site/` folder automatically when this branch is pushed. Nothing is live
until you commit and push.

## Each week, do all four

1. **One new article** — take the first unchecked topic from the backlog below.
2. **One new suburb/area page** — take the first unchecked area from the backlog below.
3. **SEO health check** — `python3 build.py && python3 tools/check.py`. Fix every ERROR. Fix
   WARNs where it's a real improvement. Also review: internal links from new pages to related
   pages (at least 2 each way), the home page article list, and that `site.json` `css_version`
   is bumped if `static/styles.css` changed.
4. **Email a summary** to ashtongauci@gmail.com (Gmail connector): subject
   "IIE website: weekly update <date>", listing pages added (with live URLs), fixes made,
   and anything that needs Ash's input. If Gmail isn't available, write the summary into
   `updates/<date>.md` and commit it.

Then: tick the backlog items, add a line to the changelog at the bottom, commit with a
clear message, and push to the same branch.

## How content works

- Content lives in `content/articles/` and `content/areas/` as `.html` files. Each starts with a
  `<!--meta {json} -->` header; copy an existing file as the pattern. Keys are documented at the
  top of `build.py`.
- `slug` must be `articles/<kebab-case>` or `areas/<kebab-case>`. Never change an existing slug.
- `date` = today (ISO). When you materially revise an existing page, set `updated` too.
- Placeholders available in content: `{{PHONE}}`, `{{PHONE_TEL}}`, `{{EMAIL}}`, `{{CTA}}`,
  `{{AREA_LIST}}`, `{{SYDNEY_LIST}}`, `{{ILLAWARRA_LIST}}`, `{{QUOTE_FORM}}`.
- Area pages need `"region": "sydney"` or `"region": "illawarra"` and an `order` number.
- No photos on the site (Ash's decision). Don't add any images, stock or otherwise.
- The logo is in `brand/` and `static/logo*.png`. Don't change it.
- Never edit files in `site/` by hand; always run `python3 build.py`.

## Writing rules (these protect the business, follow them exactly)

- Australian English. Plain, direct, written for builders, developers and homeowners.
- 600–1,100 words for articles, 350–600 for area pages, plus 2–3 FAQ entries in the meta.
- Title 30–65 chars ending in "| IIE" where it fits; description 110–165 chars; one H1.
- Each area page must contain genuinely local content: the kind of building work happening
  there, ground/site conditions, housing stock, the council by name. Never produce a page
  that is another area page with the suburb names swapped. Google penalises that.
- **Never invent** prices, turnaround times, testimonials, reviews, project examples, client
  names, statistics, or credentials. Credentials you may state: CPEng, NER, professional
  indemnity insured.
- Don't quote specific council clauses, legislation section numbers or standards unless you
  have verified them with a web search this session and they are current.
- Don't claim the site ranks for anything or promise outcomes.
- Every page links to `/quote/` (the `{{CTA}}` band is added automatically on articles/areas).

## Backlog: articles

- [x] What is a dilapidation report, and when do you need one?
- [x] Dilapidation reports for swimming pool excavation
- [x] Pre- vs post-construction dilapidation reports
- [x] What to do if your neighbour's building work cracks your house
- [x] Dilapidation reports for demolition: what builders need before the excavator arrives
- [x] Rock breaking and vibration: protecting neighbouring homes on Illawarra sites
- [x] How to read a dilapidation report (with a sample defect schedule explained)
- [x] Should a neighbour let the builder's engineer inspect their home?
- [x] Dilapidation reports for strata buildings next to a development
- [x] Crack widths explained: hairline, fine, moderate and severe
- [x] Dilapidation reports for road, drainage and civil works
- [x] Mine subsidence districts in the Illawarra and what they mean for building nearby
- [x] Dilapidation reports for duplex and dual occupancy builds
- [ ] Party walls in terraces: what gets inspected and why
- [ ] Basement excavation and dewatering: risks to neighbouring properties
- [ ] Dilapidation reports for granny flats and secondary dwellings
- [ ] How long before works should a dilapidation report be done?
- [ ] What happens if a neighbour refuses access for a dilapidation inspection
- [ ] Dilapidation reports for council and public assets (kerbs, footpaths, pits)
- [ ] Dilapidation reports for piling works
- [ ] Builder's checklist: council dilapidation conditions in Wollongong and Shellharbour
- [ ] Dilapidation reports for Sydney basement excavation in sandstone
- [ ] Terrace renovations in the Inner West: protecting the house next door

## Backlog: area pages

- [x] Wollongong
- [x] Shellharbour
- [x] Kiama
- [x] Nowra and Shoalhaven
- [x] Sydney (hub page listing all Sydney areas)
- [x] Sutherland Shire
- [x] St George
- [x] Inner West
- [x] Eastern Suburbs
- [x] North Shore
- [x] Parramatta and the Hills
- [x] Canterbury-Bankstown
- [x] Campbelltown and Macarthur

Alternate between Sydney and Wollongong/Illawarra each week (Ash covers both equally).

- [x] Northern Beaches (areas/northern-beaches) — sydney
- [x] Dapto (areas/dapto) — illawarra
- [x] Ryde and Hunters Hill (areas/ryde) — sydney
- [x] Thirroul and the Northern Suburbs (areas/northern-suburbs-wollongong) — illawarra
- [x] Liverpool and Fairfield (areas/liverpool) — sydney
- [x] Wollongong CBD (areas/wollongong-cbd) — illawarra
- [x] Hills District: Castle Hill, Kellyville, Norwest (areas/hills-district) — sydney
- [x] Shell Cove (areas/shell-cove) — illawarra
- [x] City of Sydney: Surry Hills, Redfern, Alexandria (areas/city-of-sydney) — sydney
- [x] Albion Park (areas/albion-park) — illawarra
- [ ] Strathfield, Burwood and Canada Bay (areas/inner-west-strathfield) — sydney
- [ ] Figtree and Unanderra (areas/figtree) — illawarra
- [ ] Penrith and Blue Mountains foothills (areas/penrith) — sydney
- [ ] Gerringong (areas/gerringong) — illawarra
- [ ] Blacktown and Rouse Hill (areas/blacktown) — sydney
- [ ] Calderwood and Tullimbar (areas/calderwood) — illawarra
- [ ] Hornsby and Ku-ring-gai (areas/hornsby) — sydney
- [ ] Helensburgh (areas/helensburgh) — illawarra
- [ ] Botany and Mascot (areas/botany) — sydney
- [ ] Berry (areas/berry) — illawarra
- [ ] Ulladulla and Milton (areas/ulladulla) — illawarra
- [ ] Huskisson and Vincentia (areas/jervis-bay) — illawarra

When a backlog runs out, add 10 new well-chosen items to it (based on what's already
published and what people in the area search for) and carry on.

## Changelog

- 2026-10-18 — Site launched: home, quote form, 5 area pages, 3 articles.
- 2026-10-18 — New logo, phone 0450 787 971, 8 Sydney area pages. (Real photos added then removed at Ash's request.)
- 2026-10-18 — Weekly: article "What to do if your neighbour's building work cracks your house", Northern Beaches area page; internal links from North Shore, two articles, Sydney hub and home FAQ.
- 2026-10-25 — Weekly: article "Dilapidation reports for demolition", Dapto and West Dapto area page; internal links from Wollongong, Shellharbour, St George and two articles; Dapto added to site.json area_served.
- 2026-11-01 — Weekly: article "Rock breaking and vibration on Illawarra sites", Ryde and Hunters Hill area page; internal links from Kiama, Wollongong, pool article and home page (article) and North Shore, Parramatta, Inner West and Sydney hub FAQ (area); Ryde and Hunters Hill added to site.json area_served.
- 2026-11-08 — Weekly: article "How to read a dilapidation report" (with illustrative sample defect schedule; new responsive table styles, css_version 7), Thirroul and the Northern Suburbs area page; internal links from home, what-is, pre-vs-post and neighbour-cracks articles (article) and Wollongong, Dapto and rock breaking article (area); Thirroul and Bulli added to site.json area_served.
- 2026-11-15 — Weekly: article "Should a neighbour let the builder's engineer inspect their home?", Liverpool and Fairfield area page; internal links from home FAQ, what-is and neighbour-cracks articles (article) and Parramatta, Canterbury-Bankstown, Macarthur and Sydney hub FAQ (area); Liverpool and Fairfield added to site.json area_served.
- 2026-11-23 — Weekly: article "Dilapidation reports for strata buildings next to a development", Wollongong CBD and North Wollongong area page; internal links from demolition article, Sydney hub, St George and Wollongong (article) and Wollongong, Dapto, Thirroul/northern suburbs and the strata article (area); North Wollongong added to site.json area_served.
- 2026-11-30 — Weekly: article "Crack widths explained" (damage category table verified against CSIRO's 2024 guide reproducing AS 2870-2011 Table C1), Hills District area page (Castle Hill, Kellyville, Norwest, Bella Vista, Box Hill); internal links from home, how-to-read and neighbour-cracks articles (article) and Parramatta, Ryde and Sydney hub FAQ (area); Castle Hill, Kellyville and Bella Vista added to site.json area_served.
- 2026-12-07 — Weekly: article "Dilapidation reports for road, drainage and civil works" (TfNSW property condition survey process and Roads vibration guideline references to BS 7385 / DIN 4150 verified this session), Shell Cove area page (The Waterfront, Shellharbour Village, Barrack Point; harbour construction and acid sulfate soil history verified from Frasers and a 2018 coastal conference paper); internal links from home, Dapto, demolition and rock breaking articles (article) and Shellharbour, Kiama, Dapto and rock breaking article (area); Shell Cove added to site.json area_served.
- 2026-12-14 — Weekly: article "Mine subsidence districts in the Illawarra region" (district list, approvals under EP&A Act s4.46 integrated development, and Coal Mine Subsidence Compensation Act 2017 compensation verified from Subsidence Advisory NSW this session; official list has no Illawarra/Wollongong district, nearest are Appin, Wilton, Bargo, Picton, South Campbelltown), City of Sydney area page (Surry Hills, Redfern, Waterloo, Alexandria; Waterloo renewal figures from Homes NSW, Botany Sands from the Waterloo South geotechnical study); Wollongong page subsidence sentence corrected; internal links from Wollongong, Macarthur, rock breaking and crack widths articles (article) and Inner West, Eastern Suburbs and Sydney hub FAQ (area); Surry Hills, Redfern, Waterloo and Alexandria added to site.json area_served.
- 2026-12-21 — Weekly: article "Dilapidation reports for duplex and dual occupancy builds" (Low and Mid-Rise Housing Policy stage 1 start date 1 July 2024, statewide R2 dual occupancy permissibility and Low Rise Housing Diversity Code complying pathway verified from NSW Planning this session), Albion Park area page (Albion Park, Albion Park Rail, Tullimbar, Yellow Rock; Terry's Meadows/1887 railway history, Shellharbour Airport ownership and 2021 terminal, M1 extension Yallah–Oak Flats with 210 m Macquarie Rivulet bridge, and the draft Macquarie Rivulet Floodplain Risk Management Study verified this session); internal links from Canterbury-Bankstown, Sutherland Shire, Shellharbour, Dapto and what-is article (article) and Shellharbour, Shell Cove, Kiama and Dapto (area); Albion Park and Albion Park Rail added to site.json area_served.
