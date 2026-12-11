# Plan

## Goal

Kursanzeige is an iPad app for one reader with low vision. The reader
cannot read normal finance apps. The app shows a small, fixed set of
stock, index and currency prices with large bold text and high contrast.
It reads the prices aloud. Color is never the only signal.

The reader also uses Schlagzeilen. Both apps must look and work the same
way: the top bar, the bottom bar, the settings and the read aloud.

Rules that all work follows:

- Text is large and bold, in Atkinson Hyperlegible Next.
- Each text has a contrast of at least 4.5 to 1, each button edge 3 to 1.
- Prices change only when the reader taps „Aktualisieren“.
- The app works offline with the last refresh.
- Each layout fits in portrait and in landscape, in light and in dark,
  also on the 1024 × 768 pt screen of the reader (Display Zoom).

## Current state

As of 2026-12-11.

Each push to `main` builds in Xcode Cloud and goes to TestFlight. The
app has these parts:

- Table: one table per group (Index, Währungen, Schweiz, USA, Europa,
  Welt). Price and change for the day, 1 or 3 months, and 1 year or
  year to date. A tap on a column header sorts. A sideways swipe
  changes the group.
- Top bar: the title „Kurse“ with the time of the last refresh,
  „Aktualisieren“ and „Einstellungen“, as in Schlagzeilen.
- Chart page: 1 month, 3 months, 1 year and 5 years. A thick line in
  the color of the change, thinned to at most 75 points. A swipe or
  the bottom buttons step to the next chart. The change of the range
  goes below the chart, or left of it in a low space as in landscape.
- Read aloud: the table and the chart page. AirPods, the lock screen
  and VoiceOver control it.
- Settings: appearance, speech rate, the columns that the voice reads,
  and the list of instruments per group.
- Data: daily closes from the unofficial Yahoo Finance chart endpoint,
  with retry and a local cache.

No box in `docs/device-checks.md` is ticked yet.

## Milestones

Each milestone is done only when its gate passes.

- [x] **1. First app on TestFlight** — table, chart, refresh, cache,
  constituents per group, Xcode Cloud build.
  Gate: a push to `main` gives a TestFlight build.
- [x] **2. Chart page for low vision** — large text, thick line, line
  thinning, previous and next chart, swipe, one-month range.
  Gate: `swift test` passes.
- [x] **3. Read aloud and dark appearance** — read aloud on both
  pages, currency and „Punkte“ in the voice, Premium voice, palette
  with contrast tests.
  Gate: `swift test` passes, also with
  `swift test -c release -Xswiftc -enable-testing`.
- [x] **4. Same look and use as Schlagzeilen** — bottom bar, landscape,
  settings page, top bar with „Kurse“ and the refresh time.
  Gate: the UI tests pass on the iOS 27 simulator.
- [x] **5. Chart page layout in landscape** — the change left of the
  chart, the title line trimmed.
  Gate: `ChartArrangementTests` and `ChartLayoutUITests` pass. A
  screenshot on the iPad Pro 13-inch shows no overlap, also with
  Display Zoom (1024 × 768 pt).
- [ ] **6. Device checks** — all boxes in `docs/device-checks.md`.
  Gate: each box is ticked on the iPad Pro 13-inch with a TestFlight
  build. Each failure has a fix or an entry under Decisions.

No milestones come after milestone 6 for now (2026-12-07).

## Decisions

- **TestFlight only.** The app is personal, so it stays on TestFlight
  and does not go to the App Store (2026-12-07).
- **Yahoo Finance chart endpoint.** There is no official free API. Only
  `YahooFinanceClient` knows the endpoint, so a change there touches one
  file. Risk: it can change without notice. The app stays with Yahoo for
  now. A second data source can come later (2026-12-07).
- **Refresh only on a tap.** Data that changes by itself could confuse
  the reader. The time of the last refresh shows the age.
- **One history for table and chart.** A refresh stores five years of
  closes per symbol. The chart opens at once, also offline, and its
  change equals the table change.
- **Logic in `KursanzeigeKit`.** All logic is in the Swift package and
  has tests with `swift test`. The app target has only the SwiftUI views.
- **XcodeGen.** `project.yml` is the source. The `.xcodeproj` is not
  in git. `ci_scripts/ci_post_clone.sh` generates it on Xcode Cloud.
- **Release tests for concurrency.** Xcode Cloud only archives and runs
  no tests. A Release build crashed on TestFlight, but not in Debug. Run
  the package tests in Release mode after a change to concurrency code.
- **UI tests on the iOS 27 simulator.** The iOS 26.5 simulator does not
  turn the app, and the `ChartSwipeUITests` swipe tests fail there. On
  the iOS 27 iPad Pro 11-inch, all three pass (2026-12-07).
- **Line thinning with LTTB.** It keeps sharp drops and shows only real
  closes. 75 points gave a calm line.
- **A tap on Nächste or Vorherige is silent.** The reader sees the
  yellow row. AirPods, the lock screen and VoiceOver still read the row.
  This differs from Schlagzeilen.
- **Rows by name only.** The voice, the table and the status line do not
  use row numbers.
- **Chart in one layout for both orientations.** The reader chose it from
  three mockups. The chart keeps a ratio from 1.5 to 2 (`ChartShape`).
- **Change of the range at the side in a low space.** `ChartArrangement`
  puts the change below or left of the chart, at the place that gives
  the larger chart. Below the chart, the change took height that the
  chart needs in landscape (2026-12-11).
- **Speech rate.** 0.91, 1.0 or 1.1 times the default rate. „Normal“ is 1.0.
- **Full screen only.** The app does not take part in Split View, because
  the table needs the full width.

## Open questions

- To investigate: when does the TestFlight build stop working on the
  iPad of the reader? A TestFlight build probably expires 90 days after
  its upload. Find out how to keep a working build on the iPad.
- On a screen 744 pt high in landscape, the current price label almost
  touches the low label of the chart. Is the gap large enough on the
  iPad of the reader? A screenshot from that iPad can tell.
