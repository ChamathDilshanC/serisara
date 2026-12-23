# 0015: Photos of places from Wikimedia Commons, stored by us

**Status:** Accepted on 2026-12-23. Implemented in `serisara-backend` (`scripts/import_commons_photos.py`, the `photo` field of the API) and `serisara-mobile` (photo credits). Run on the hosted database on 2026-12-23 with the maintainer's authorization: 84 photos for 28 of the 32 curated places.

## Context

The curated places had no photos. The maintainer asked for images of the popular places, taken through an API with a cache, so that the same request is not made again and again. Photos from Google may not be stored ([ADR 0006](0006-no-stored-google-content.md)), and photos without a clear licence may not be shown at all.

## Decision

- Photos come from **Wikimedia Commons**, under CC0, CC BY, CC BY-SA or in the public domain: first the lead photo of the place's English Wikipedia article, if the article lies within 8 km, then files taken within 400 m whose names contain the name of the place. At most three per place, JPEG, at least 1,000 pixels wide, without maps, logos or photos of hotels.
- A one-off script, not the API, asks Wikimedia. It downloads each file once at 1,280 pixels into the public bucket `place-photos`, served with a cache lifetime of a year, and records the author, licence, licence link and source page in `place_photos`. It skips places that already have photos, so a second run asks only about the rest.
- The API returns the first photo with every place and all of them on a place's page, always with their credit. The app shows "Photo: author · licence", linking to the page of the file.

## Alternatives

- **Linking to Wikimedia's servers from the app:** no storage, but every phone would ask Wikimedia, and a renamed or deleted file would break the app.
- **Unsplash or Pexels:** pleasant photos, but rarely of the exact place, and their API terms ask for attribution and requests through their API.
- **Our own photos only:** the best long-term source, but none exist yet. They can be added beside the imported ones.

## Consequences

- No request to Wikimedia at run time, and no cost.
- CC BY and CC BY-SA require the credit wherever a photo is shown; the app shows it on cards and on the place's page.
- Four places have no photo yet and show the brand gradient. Bad choices are replaced by deleting the row and the file and adding another photo.
