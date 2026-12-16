# Data Provenance and Trust

The app displays data from four sources. Each is labeled or visually distinguishable; the app does not present third-party estimates as official results or local observations as provider facts.

## 1. Sources

| Source | Data | Authority |
|---|---|---|
| FTCScout REST/GraphQL | Team identity, events, schedule, rankings, match results, alliance scores, OPR, event roster | Third-party public aggregator. Not FIRST. |
| Firestore | Team records, roster, roles, chat, announcements, votes, watchlist, season, budget/ledger, purchase requests, part plan, meeting minutes | The team's own workspace; authoritative for team-created data. |
| On-device SwiftData/files | Drafts, outbox, projection, film, markers, model cache, settings | Local device only; can be stale or unsynced. |
| On-device assistant | Explanations, selected facts, film-frame observations | Generated text. Not a source of record. |

Finance, purchase, part-plan and meeting values are typed by the team. There is no bank, card, vendor or payment-provider feed, no exchange-rate lookup, and no inferred amount. Totals in the app are deterministic integer-cent sums over the records the team entered; an amount shown as remaining is not a bank balance. See [`operations.md`](operations.md).

FIRST's own API is not used. It requires a username/token and has use restrictions, and embedding FIRST credentials in a client would be inappropriate. The app links out to the official FIRST event page instead.

## 2. FTCScout fetch behavior

`FTCScoutAPIClient` is an actor with a file cache.

| Behavior | Value |
|---|---|
| REST base | `https://api.ftcscout.org/rest/v1` |
| GraphQL | `https://api.ftcscout.org/graphql` |
| Cache key | SHA-256 of a namespaced request key |
| Fresh lifetime | 180 seconds |
| Stale threshold | 300 seconds or any fallback |
| Request timeout | 10 seconds |
| Coalescing | Identical in-flight requests share one task |
| Retry | One retry for 429/5xx (`Retry-After` 0–3 s or 0.8 s), one retry after 650 ms for timeout/connection loss/cannot connect |
| 404 | `unavailable`, no retry |
| Decode failure | `badData`; never silently serves cache |
| Transport/HTTP failure with cache | Serves the last decodable cache with `fallback = true` and the original `fetchedAt` |

`ScoutFeed` carries `value`, `fetchedAt`, and `fallback`. `isStale` is true when fallback is true or the data is older than 300 seconds.

## 3. Endpoints in use

| Purpose | Request |
|---|---|
| Team events | GraphQL `teamByNumber(number).events(season)` |
| Event detail | GraphQL `eventByCode(season, code)` |
| Event roster names | GraphQL `eventByCode.teams.team { number name }` |
| Team search | GraphQL `teamsSearch(searchText, limit: 25)` |
| Event search | GraphQL `eventsSearch(season, searchText, limit: 25)` |
| Team identity | REST `/teams/{number}` |
| Team season history | REST `/teams/{number}/events/{season}` |
| Event matches | REST `/events/{season}/{code}/matches` |
| Event standings | REST `/events/{season}/{code}/teams` |

Every decoded match is checked against the requested season and event code. Duplicate match IDs and duplicate event IDs are removed. A GraphQL response with non-empty `errors` is rejected rather than partially rendered.

## 4. Live verification

On 2026-12-06, direct requests to the production FTCScout API returned:

- `GET /rest/v1/teams/36611` → `Wild Circuits`, rookie year 2026, Trenton, NJ, sponsor Code Ninjas Robbinsville.
- `teamByNumber(36611).events(2026)` → three events: `USNJGLN` (2026-10-10, Rowan University), `USNJSOM1` (2026-10-24, Holmdel High School), `USNJSOM3` (2026-11-15, Williamstown Middle School), all `America/New_York`.
- `GET /rest/v1/events/2026/USNJSOM3/matches` → played qualification matches with scheduled/actual ISO-8601 timestamps and red/blue score objects.

This confirms the live field names and shapes used by the decoders. It does not prove the signed-in app rendered them on a device.

## 5. What is official, estimated, or observed

- **Official FIRST results:** not fetched directly. Match scores shown are FTCScout's copy; the app links to FIRST for the official record.
- **OPR:** decoded from FTCScout and labeled as an external estimate, not an official ranking.
- **Rankings:** provider standings, not computed by the app.
- **Scouting observations:** created by a named team member, with author, timestamp, season, and schema version. They are opinions/measurements, not official stats.
- **Pit reports:** authored observations; text fields are not verified facts.
- **Readiness/checklists/issues:** team-created operational state.
- **Assistant text:** generated; must not be treated as a rulebook citation or a score.

## 6. Missing data versus zero

- A missing count is `nil`/absent and renders as "—" or an explanatory line.
- A real zero is stored as `0` and renders as `0`.
- Missing schedules do not produce a countdown.
- Missing rankings do not produce a rank of 0.
- Missing scores do not produce a 0–0 result.
- A match with no `hasBeenPlayed` and no scores is not shown as final.
- An event with no location shows no venue line, not a fabricated one.

## 7. Time and time zones

- Provider event dates are calendar strings (`yyyy-MM-dd`) interpreted in the event's IANA time zone.
- Match timestamps are ISO-8601 with fractional seconds when supplied; the app parses both fractional and whole-second forms.
- The brief and schedule display event-local time when the provider supplies `timezone`; otherwise the device time zone is used and the label does not claim otherwise.
- Countdowns are derived from the scheduled start and are suppressed when the value is missing or the match is already final.
- Delayed matches are a known edge case: `upcomingMatch` can drop a scheduled match after its start time unless it is marked played.

## 8. Local and synced data

- A record's `author` is the Firebase UID of its creator; `actor` is the UID of the last writer.
- `revision` is a client-generated UUID; `prior` is the revision the writer saw. Firestore rejects a stale prior.
- `updatedAt` is a server timestamp.
- Inventory changes are paired with an immutable stock-history document containing before/after and actor.
- An unsent write is visibly "Waiting to sync" or "Needs attention"; it is never shown as "Shared with team".
- A fallback provider response is marked stale; a cached record set is read-only until the listener reconnects.

## 9. Film and assistant provenance

- Film files are copied into the account/team private folder. They are never uploaded by this build.
- Manual markers are user-created and stored locally.
- Apple Foundation Models runs on device; the app sends only the question, selected facts, and (for film) three stills to the system model.
- MLX model files come from a pinned Hugging Face revision and are hash-verified before use.
- Assistant answers are not stored as team records and are not attributed to a coach.
- Film observations include the actual sampled frame timestamp and explicitly avoid scores, penalties, motion between frames, and identity claims.

## 10. Trust presentation rules

- Every provider surface shows the provider name and a retrieval time or stale badge.
- A refreshed value replaces the old value; a failed refresh keeps the old value with a fallback marker.
- The app never claims "live" for cached data.
- The app never merges independent scouting reports into a single "consensus" number silently.
- The app does not identify students in assistant output; prompts instruct against it.
- No analytics SDK, advertising SDK, or third-party AI endpoint is present.
