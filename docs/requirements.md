# Handloading Data App – Requirements Summary

Based on answered questionnaire.

## Load Log / Spreadsheet
- **Core fields**: Caliber, bullet (type/weight/lot/manufacturer), powder (type/charge/lot/manufacturer), primer (type/manufacturer), brass (lot/prep/manufacturer), OAL, seating depth, crimp, **average FPS**.
- **Custom notes**: Free-form notes field.
- **Layout**: Prefer to see both row and card options before deciding.
- **Ladders / tests**: Group related entries (e.g., 43.3 / 43.6 / 43.9 gr) as a single test. Identify nodes as flat velocity spots across charge increments (typically 5-shot groups); mark the node / best result.

## Process Notes & Attachments
- **Typical notes**: Case prep method, seating depth, primer brand, bullet brand/size/weight, brass brand (thickness/volume differences matter), sizing die type + manufacturer, neck bushing size, mandrel size, best seating depth for accuracy.
- **Attachments**: Photos/files optional, not required.
- **Scope**: Notes at all levels — per-load, per-lot, and per-session.
- **AMP Press linking**: Via shared lot numbers and test lots.

## AMP Press Integration
- **Key data**: Peak seating force (indicates case prep success/failure). Full force curves (vertical = force, horizontal = ram movement) and ability to flag anomalous readings. Timestamps secondary.
- **Current export**: .ABP files from the AMP app; also supports CSV export.
- **Import**: Prefer direct import of .ABP (or CSV) files if feasible; otherwise summary values (peak / average force).
- **Matching**: Shared lot ID tied to the test and chronograph data.

## Chronograph (Garmin Xero C1 Pro)
- **Preferred input**: Bluetooth sync or ShotView import. Note: ShotView is iOS/Android; macOS can mirror iPhone apps.
- **Stats to store**: Mean velocity, SD, ES, min/max, full raw string.
- **Typical string size**: ~20 shots (sometimes more).
- **Outliers**: Ability to exclude cold-bore or other shots (as in ShotView).
- **Linking**: Automatic link to loads/lots with manual override.

## Analysis / Correlation
- **Variables to plot vs SD/ES or group size**:
  - Powder charge
  - Seating depth
  - AMP Press peak force
  - Brass lot / brand (volume differences: thicker Lapua/Peterson vs thinner Hornady)
  - Primer brand
  - Bullet brand + weight
- **Chart types**: Scatter, trend lines, and side-by-side comparisons.
- **Common tests**: Powder charge ladders (typically 5-shot groups at incremental charges, looking for velocity nodes / flat spots) and seating depth relative to lands (measured with Hornady OAL gage + modified case).
- **Accuracy node definition**: Flat velocity region across two adjacent charge weights (5-shot groups), followed by a velocity increase on the next charge.
- **Flags**: Yes — highlight lowest SD, best nodes, etc.

## Lot & Component Tracking
- **Track lots for**:
  - Bullets (manufacturer, type, weight)
  - Primers (manufacturer, type)
  - Brass cases (manufacturer, type)
  - Powder (manufacturer, type, grains used)
  - Seating depth associated with the accurate load
- **Inventory**: Quantity on hand + automatic deduction when logging a load.
- **Searchable**: Yes.
- **Cost**: Enter purchase prices for bullets, primers, powder, and brass; calculate cost-per-round. Also track quantity.

## Export / Platform
- **Formats**: PDF and CSV.
- **Sync**: Cloud + local.
- **Devices**: Phone, tablet, desktop.
- **Offline**: Required.

## Load Recipes
- Clone and vary for testing.
- Full version history.
- Ability to mark favorite / node loads.

## Additional Requirements
- Separate research notes section organized by cartridge/caliber (free-text + tags + links to loads + structured fields).
- Seating depth to lands: measured with Hornady OAL gage using modified case and actual bullet; record the resulting OAL / distance.
- Goal: Maximize automation.
- No hard deal-breakers identified until a working UI is available for evaluation.
- **Primary platform for first version**: Desktop.

## Architecture (decided)
- **Platform**: Native Mac app
- **Tech**: Swift + SwiftUI
- **Minimum OS**: macOS 15+
- **Storage**: Local-first (SwiftData)
- **Charts**: Swift Charts
- **Distribution**: Standalone `.app` (or Mac App Store)
- **Offline**: Full offline support required
- **Primary device**: Desktop (Mac Pro)

## Key Priorities (derived)
1. Tight linking of AMP Press peak force + lot data + chronograph SD/ES.
2. Grouped ladder/test structure with “best result” marking.
3. Detailed case-prep and component notes (especially brass volume, dies, bushings).
4. Offline-capable with cloud backup.
5. Clear analysis views for charge and seating-depth workups.
