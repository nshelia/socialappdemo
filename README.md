# Spec Document — Location-Based Feed ("Who's Around")

## Feature Summary

A proximity-based social feed that shows posts from people at or near the user's current location, with nearby location browsing and friend filtering.

---

## Front-End Behavior & States

### Location Feed (`LocationFeedView`)

| State | Trigger | UI |
|---|---|---|
| **Permission Not Determined** | First launch, location never requested | Illustration + "Enable Location" CTA button |
| **Permission Denied/Restricted** | User denied in system prompt or MDM | Error status view with "Open Settings" button |
| **Loading** | Permission granted, fetching feed | Skeleton shimmer placeholders for location card + posts |
| **Loaded (with data)** | API returns feed with ≥1 post | Current location header → horizontal scrollable location chips → post cards |
| **Empty** | API returns feed with 0 posts | Empty state illustration: "No one's here yet — be the first to post!" with camera CTA |
| **Error (network)** | Request fails or times out | Retry-able error state with icon, message, and "Try Again" button |
| **Error (location timeout)** | GPS fix takes >10s | Falls back to default coordinate (SF); shows subtle banner "Using approximate location" |

### Feed Filters (in `HomeFeedView`)

- **My Friends** (default): Standard reverse-chronological friend post feed
- **Nearby**: Shows `LocationFeedView` — all users at/near current location
- **Friends of Friends**: Extended network feed

### Nearby Location Chips (`LocationsListView`)

| State | UI |
|---|---|
| Loading | Horizontal row of placeholder capsules |
| Loaded | Scrollable chips with location image + name; tapped chip expands to `NearbyLocationCard` |
| Error/Empty | Chips section hidden |

### Post Cards (`PostCardView`)

- Dual-image display (front/back camera) with picture-in-picture toggle
- Author header: avatar, display name, relative timestamp, optional "late" badge
- Footer: caption, emoji reactions row, comment count
- Tap PiP thumbnail to swap front/back images

---

## Data Model / API Contract

### Models

```
User { id: UUID, username: String, displayName: String, avatarURL: URL }

Post { id: UUID, author: User, frontImageURL: URL, backImageURL: URL,
       caption: String?, location: String?, postedAt: Date,
       lateBy: TimeInterval?, reactions: [Reaction], commentCount: Int }

Reaction { id: UUID, emoji: String, user: User }

Location { id: UUID, name: String, imageURL: URL,
           coordinate: { lat: Double, lng: Double },
           address: String, walkingMinutes: Int,
           peopleCount: Int? }

```

**Notes on `peopleCount`:**
- Lives only on `Location`, returned by `/location/nearby`. Powers "X people here" labels on nearby location chips.
- Server-computed aggregate — the client never derives it from post authors, since not everyone present has posted.

### API Endpoints (mocked)

| Endpoint | Method | Params | Response |
|---|---|---|---|
| `GET /location/feed` | GET | `locationId` | `[Post]` — posts at the given location |
| `GET /location/nearby` | GET | `lat`, `lng` | `[Location]` — nearby places with walking distance and people count |
| `GET /feed/friends` | GET | — | `[Post]` — friend posts, reverse-chronological |
| `GET /feed/fof` | GET | — | `[Post]` — friends-of-friends posts |

> All endpoints require an `Authorization: Bearer <token>` header.

Response example for `/location/feed?locationId=uuid`:

```json
[
  {
    "id": "uuid",
    "author": { "id": "uuid", "username": "liam_p", "displayName": "Liam Park", "avatarURL": "..." },
    "frontImageURL": "...",
    "backImageURL": "...",
    "caption": "Coffee break",
    "location": "WeWork Coworking",
    "postedAt": "2026-05-02T14:30:00Z",
    "lateBy": null,
    "reactions": [{ "id": "uuid", "emoji": "🔥", "user": { "..." } }],
    "commentCount": 3
  }
]
```

### State Management

- **`LocationFeedViewModel`**: Holds `LoadingState<[Post]>` for current feed, `[Location]` for nearby list, and `Location?` for current location
- **`LocationPermissionManager`**: Wraps `CLLocationManager`; exposes `status`, `currentCoordinate`, `locationError`
- **`AppRouter`**: Controls active tab, camera modal visibility, and selected feed filter

---

## Edge Cases & Error Handling

| Edge Case | Handling |
|---|---|
| **Location permission revoked mid-session** | `LocationPermissionManager` observes auth changes; view reactively switches to denied state |
| **GPS accuracy > 5km** | Location discarded; continues waiting until timeout, then falls back to default coordinate |
| **GPS timeout (>10s)** | Falls back to hardcoded SF coordinate; subtle UI indicator shown |
| **Network failure on feed fetch** | `LoadingState.error` displayed with user-friendly message from `LocationError` enum + retry button |
| **Network failure on nearby locations** | Nearby chips section silently hidden; feed still shows current location posts |
| **Empty location (no posts)** | Empty state with CTA to be the first poster |
| **User has no friends at location** | "My Friends" filter shows empty state; "Nearby" filter still works |
| **Very long caption** | Text truncated with line limit in feed; detail view would show full text |
| **Image load failure** | `CachedAsyncImage` shows gray placeholder; does not block card rendering |
| **Memory pressure** | `ImageCache` listens for memory warning notification and purges in-memory cache |
| **Rapid filter switching** | Each filter change cancels in-flight requests via async/await task cancellation |
| **Deep link to location** | `AppRouter` can set active tab + filter programmatically |
