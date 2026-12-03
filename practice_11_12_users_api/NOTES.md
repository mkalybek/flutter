# Notes — Practices 11–12

## Practice 11

### Level 1 — the wire (GET https://jsonplaceholder.typicode.com/users)
`200`, `Content-Type: application/json; charset=utf-8`, a JSON **array of 10 users**.

**User**
| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| id | number | int | no |
| name | string | String | no |
| username | string | String | no |
| email | string | String | no |
| address | object | Address | no |
| phone | string | String | no |
| website | string | String? | treated as optional |
| company | object | ({String name, String catchPhrase}) | no |

**address** (nested once; `geo` is nested twice: `address.geo`)
| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| street | string | String | no |
| suite | string | String | no |
| city | string | String | no |
| zipcode | string | String | no |
| geo | object `{lat, lng}` | Geo | no |
| geo.lat / geo.lng | **string** ("-37.3159") | double via `double.parse` | no |

**company**
| field | JSON type | Dart type | nullable? |
|---|---|---|---|
| name | string | String | no |
| catchPhrase | string | String | no |
| bs | string | (not read) | no |

- `GET /users/999` → **404**, body `{}` (an empty object, which is why the status is checked before the body).
- `POST /users` with `Content-Type: application/json` → **201**, the body echoes what was sent and adds `"id": 11`
  (nothing is stored: a second GET still returns 10 users).
- `GET /users?id=3` → a **list of one**, not an object.

### Level 5 — two kinds of "no network"
- Airplane mode: Offline view after _TODO_ s (expected: under one second, an immediate SocketException).
- Wi-Fi with no internet: Offline view after _TODO_ s (expected: about 10 s, the timeout).
- `screenshot_timeout.png` and `screenshot_200.png` from DevTools → Network: _TODO (needs a running app and DevTools)_.
