# Team

Fill in the bracketed names. Marks are individual: each of you must be able to change and explain your own area,
**and** your partner's.

## Owners
| Area | Owner | Reviewer |
|---|---|---|
| `lib/features/catalogue/` + its tests | [A] | [B] |
| `lib/core/api/` + `test/core/api/` | [A] | [B] |
| `lib/features/wishlist/` + its tests | [B] | [A] |
| `lib/features/auth/`, `lib/core/storage/` + tests | [B] | [A] |
| `lib/features/settings/`, `lib/features/about/` | [A] | [B] |
| `lib/core/app/`, `lib/core/widgets/` | [B] | [A] |
| Release (signing, env, icon, splash, Releases) | [A] | [B] |

Split: **by feature**. A owns the catalogue and core/api, B owns the wishlist, auth and storage. Settings and release are shared as above.

## Workflow
- Branches `feature/<name>`. A pull request goes to `main`, and the **other** person reviews it and merges it.
- Every PR that changed something gets at least one review comment. Nothing is pushed straight to `main`.

## Backend
- **Catalogue + login:** `https://dummyjson.com`, public and read-only (`/products/search`, `/products/{id}`, `/auth/login`).
- **Collection:** MockAPI, base URL `https://[project-id].mockapi.io/api/v1/wishes`. Set it in `env/prod.json`
  (`COLLECTION_HOST`). Resource `wishes`, fields: `productId` (number), `title` (string), `price` (number),
  `quantity` (number), `priority` (string: low/medium/high), `buyBy` (ISO date string), `notes` (string),
  `bought` (boolean). MockAPI adds `id` (string).

## Contributions
Paste `git shortlog -sn` here on the day of the defence (neither below 35 %):
```
[output]
```

## Decisions
1. dummyjson for the catalogue: REST Countries v3 was deprecated (301 to an error), and dummyjson also has a real `/auth/login`. ([A])
2. One `ApiClient` per host (catalogue, collection), sharing one `http.Client`. ([A])
3. Sealed `ApiException` with 6 subclasses; one `ErrorView.messageFor` switch with no default. ([A])
4. `parseOrThrow` in every repository turns a failed cast into `BadResponseException` naming the resource. ([A])
5. The offline cache lives in the repository and returns `CatalogueResult(stale: true)`; the model only shows the flag. ([A])
6. Wishlist edits replace items with the server's answer; delete removes the row only after the server says yes. ([B])
7. "A product cannot be added twice" is a model rule (`DuplicateWishException`), tested, not just a disabled button. ([B])
8. Search runs on Done (`onSubmitted`), not on every keystroke; older answers are ignored by a generation counter. ([A])
9. The token is read by `ApiClient` from `SecureStore` on every request; no screen or repository sees it. ([B])
10. Route names are constants; `onGenerateInitialRoutes` stops `/login` from also pushing `/` under it. ([B])
