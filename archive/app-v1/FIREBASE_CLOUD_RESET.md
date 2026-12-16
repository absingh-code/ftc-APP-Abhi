# Firebase cloud reset (fresh season)

The app already uses a **new local database** (`FTCTeamHub.fresh2026`).  
Old **Firestore** data can still download after sign-in and fill the app again. Use this checklist for a clean cloud slate.

## 1. Publish the latest rules

1. Open [Firebase Console](https://console.firebase.google.com) → your project  
2. **Firestore Database → Rules**  
3. Paste the contents of `firestore-authenticated.rules` from this repo  
4. **Publish**

Rules now allow any signed-in user and include the new `seasonEvents` collection.

## 2. Delete old team data (optional but recommended for “brand new”)

In **Firestore → Data**, delete documents in these collections if you want nothing from previous seasons:

| Collection | What it holds |
|------------|----------------|
| `tasks` | Tasks |
| `activity` | Activity feed |
| `notebook` | Notebook entries |
| `ideas` | Ideas |
| `testRuns` | Practice / test runs |
| `batteries` | Battery log |
| `checklists` | Checklist runs |
| `inventory` | Inventory |
| `scoutingReports` | Scouting |
| `teamSettings` | Team profile |
| `sponsors` | Sponsors |
| `expenses` | Budget |
| `chat` | Team chat |
| `users` | Roster profiles (only if you want members to re-create profiles) |
| `teamMembers` | Old approval docs (no longer required) |
| `seasonEvents` | Shared calendar (safe to delete; app will re-upload) |

**Tip:** In the Console you can select a collection and delete documents in batches. Empty collections are fine to leave.

## 3. Auth providers (still required)

**Authentication → Sign-in method**

- Enable **Email/Password**  
- Enable **Google** (same project as `GoogleService-Info.plist`)

No per-UID approval step is needed anymore.

## 4. Season events in the cloud

Collection: **`seasonEvents`**

After the first signed-in device runs the new build, it **merges** the five schedule events into Firestore so every phone sees the same dates. You can also create them manually:

Document fields (example):

- `title` (string) — e.g. `1st League Meet`  
- `venue` (string)  
- `address` (string)  
- `startDate` (timestamp)  
- `endDate` (timestamp)  
- `notes` (string)  
- `isChampionship` (boolean)  
- `sortOrder` (number)

## 5. Verify

1. Build + sideload the latest IPA  
2. Sign in with Google or email  
3. Dashboard should show the season schedule  
4. Second device should get the same `seasonEvents` after sign-in  

If old tasks/chat reappear, you still have documents in those collections — finish step 2.
