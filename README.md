# Unit conversions

A monorepo for small, self-hosted measurement conversion tools.

## Converters

| Directory | Measurement | Status |
| --- | --- | --- |
| [`mm-inches/`](mm-inches/) | Length, weight and volume | Available |
| [`ios/`](ios/) | Native iPhone app for length, weight and volume | Available |
| [`volume/`](volume/) | Volume documentation | Included in mm-inches |
| [`weight/`](weight/) | Weight (grams and ounces) | Available |

The combined app serves length at `/`, weight at `/weight` and volume at `/volume`. The standalone weight service remains available independently. Shared
repository automation lives in `.github/` and is scoped to the converter it
builds.

Release tags are namespaced by converter so their versions can evolve
independently. For example, the length converter uses tags such as
`mm-inches-v0.1.3`.
