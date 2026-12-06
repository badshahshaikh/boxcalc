# BoxTrack

A Flutter Web corrugated-box price calculator. Scope: **calculation + settings only** —
no customers, no login, no backend. Settings are stored in the browser with
`shared_preferences`.

## Run

Requires Flutter 3.x with web support enabled.

```bash
flutter pub get
flutter run -d chrome
```

Run the engine unit tests:

```bash
flutter test
```

## Screens

- **Catalog** (opens first): Universal Box is live; Lock Bottom, Paper and Sheet show "Coming next".
- **Calculate → Universal Box**: size (inch/mm), board grade (Mono, 3/5/7 ply), colour,
  shape (RSC only in v1), quality, city, quantity. The result card shows every
  intermediate value and cost line.
- **Settings**: every rate, factor, percentage and allowance is editable and is saved
  automatically in the browser. `Reset to defaults` restores the seed values.

## Golden rule

There are **no business constants in the calculation code**. `lib/engine` imports only
`lib/models`; every rate, factor, percentage, divisor and allowance is read from
`AppSettings`. Numeric seed values live in exactly one file,
`lib/settings/defaults.dart`, used for first launch and reset. Unit conversions
(mm per inch, square mm per square metre, grams per kg, cubic mm per cubic cm,
percent divisor) are settings too, so they can be edited and reset like everything else.

## Folder structure

```
lib/
  engine/     calculator.dart, validation.dart, calculation_exception.dart (pure Dart)
  models/     enums.dart, box_spec.dart, settings.dart, breakdown.dart
  settings/   defaults.dart, settings_codec.dart, settings_store.dart
  screens/    catalog_screen.dart, universal_box_screen.dart, result_card.dart,
              settings_screen.dart
  widgets/    illustrations.dart, option_card.dart, number_field.dart,
              ui_kit.dart, app_theme.dart
test/engine/  calculator_test.dart
web/          Flutter web host
```

## Calculation (as shown on the result card)

With `u` = editable unit settings:

- `size_mm = size × (mm per inch when unit is inch)`
- `blank_length = 2 × (L + W) + glue flap (grade) + crease allowance × creases`
- `blank_width = H + W + width allowance` (outer flaps are `W/2` each)
- `area_m2 = blank_length × blank_width / square mm per square metre`
- Layers: 3 ply = 2 liners + 1 flute + adhesive; 5 ply = 3 + 2 + adhesive;
  7 ply = 4 + 3 + adhesive; Mono = one layer with its own GSM/rate.
- `effective fluting GSM = fluting GSM × take-up factor for the quality's flute`
- `layer kg = area_m2 × effective GSM / grams per kg`
- `board GSM = sum of effective layer GSM` and `weight per box = sum of layer kg`
- Outer liner rate follows box colour (Brown→kraft, White→white, Red→red);
  inner liners always use the kraft liner rate; adhesive uses the adhesive rate.
- `material = sum(kg × that layer's rate per kg)`
- `material after wastage = material / (1 − slab percent / percent divisor)`
- Conversion is chosen per kg, per sheet or per box (one blank sheet per box).
- Packing and overhead are each either an amount per box or a percent of
  **material after wastage**. Setup cost is divided by quantity.
- `cost = material after wastage + conversion + packing + overhead + setup/quantity`
- `price before GST = cost × (1 + markup)` **or** `cost / (1 − margin)`, per mode.
- Shipping: `chargeable kg = volumetric weight` when the volumetric switch is on,
  otherwise actual board weight; `volumetric kg = (L×W×H / cubic divisor) / volumetric divisor`.
  `shipping per box = chargeable kg × city rate`.
- `GST = gst% × (price before GST + shipping when the switch is on)`
- `price with GST = price before GST + GST`
- `order total = (price with GST + shipping per box) × quantity`

Shipping is displayed as a separate per-box line and is added to the order total;
GST on shipping is included in "price with GST" only when the switch is on.

## Validation

Length/width/height must be positive, quantity at least 1, city must exist in the
editable city list, only RSC is supported in v1, margin must be below 100%,
wastage slabs must cover the quantity, and all denominators/divisors must be positive.
Errors are shown verbatim above/under the form. The Settings screen also shows a
banner when values are inconsistent.

The reference `boxtrack.html` was used for look and flow only; no logic from it
is reused.
