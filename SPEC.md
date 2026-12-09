# Spec Document — Location-Based Feed ("Who's Around")

## Feature Summary

A proximity-based social feed that surfaces posts from people in the user's area, prioritizing friend-graph connections (friends → friends-of-friends → broader community) with a progressive trust model. Designed as a retention lever that extends BeReal's close-friends ethos into shared physical spaces.

---

## Safety & Trust Framework

### Threat Model

| Threat | Risk Level | Mitigation |
|--------|-----------|------------|
| **Stalking via face+location** | Critical | 2-hour post visibility delay for stranger content; area-level location only |
| **Minor safety** | Critical | Under-18 users see friends-only; no stranger content |
| **Pattern tracking** | High | No historical location data exposed; posts auto-expire from feed after 24h |
| **Harassment** | High | One-tap report/block; rate-limited profile viewing |
| **Location inference** | Medium | Coordinates fuzzed to ~500m area; show neighborhood not venue |
| **Scraping** | Medium | Rate limiting; no bulk export; pagination with auth |

### Trust Gradient

Users see content in layers of increasing exposure, each requiring explicit opt-in:

```
Layer 1 (default): Friends at this area
  - No delay, exact venue name shown
  - Available to all users including minors

Layer 2 (opt-in): Friends-of-friends at this area
  - No delay, mutual friend count shown
  - Requires account age > 7 days

Layer 3 (explicit opt-in): Everyone at this area
  - 2-hour post visibility delay (user has left the area)
  - Area-level location only (no venue name)
  - Requires: age 18+, account age > 30 days
  - Explicit toggle in Nearby Privacy settings
```

### Consent Model (Two-Way)

**Viewing consent**: Users choose their trust level via the in-feed picker.

**Visibility consent**: Users must explicitly opt-in to appear in Nearby feeds via Settings → Nearby Privacy:
- Default: NOT visible to anyone except friends
- Users choose who can see their posts (friends / FoF / everyone)
- One-tap "Remove me from all Nearby feeds" kills switch
- Clear indicator: "X people can see this post in Nearby" on post creation

### Age-Based Restrictions

| User Age | Can View | Can Be Seen By |
|----------|----------|----------------|
| Under 18 | Friends at location only | Friends only (hardcoded) |
| 18+ (new account) | Friends + FoF | Friends + FoF |
| 18+ (account > 30 days) | All layers | Configurable |

### Data Handling & GDPR

- **Location data retention**: Coordinates deleted after feed generation (not stored persistently)
- **Post-location TTL**: Posts disappear from location feeds after 24 hours
- **No background tracking**: Foreground-only, on-demand location request
- **Data export**: Location associations included in GDPR data export
- **Right to erasure**: "Remove me" instantly removes all location associations
- **Processing basis**: Explicit consent (opt-in toggle)

---

## Differentiation from Existing Features

| Dimension | Friends Feed | FoF Feed | **Nearby** |
|-----------|-------------|----------|------------|
| Trust signal | Friendship | Mutual friend | Physical co-presence + friend graph |
| Content trigger | Daily notification | Daily notification | **Location arrival** (new trigger) |
| Discovery model | Closed (known people) | Passive (suggested) | **Active contextual** (I'm here now) |
| Retention hook | Habit (same time daily) | Curiosity | **Habit + location** (same place daily) |
| Interaction depth | High (close friends) | Medium | **Graduated** (starts with friends) |
| Unique value | Authenticity | Network growth | **Real-world serendipity** |

**Why Nearby isn't just FoF with a filter:**
- FoF is passive — content appears regardless of context
- Nearby is contextual — relevant because you're physically present
- Nearby creates a NEW trigger moment (arriving at a place)
- Nearby can catalyze IRL interactions; FoF cannot
- Nearby defaults to friends-first, preserving the core ethos

---

## Front-End Behavior & States

### Location Feed (`LocationFeedView`)

| State | Trigger | UI |
|---|---|---|
| **Permission Not Determined** | First launch, location never requested | Illustration + "Enable Location" CTA button |
| **Permission Denied/Restricted** | User denied in system prompt or MDM | Error status view with "Open Settings" button |
| **Loading** | Permission granted, fetching feed | Skeleton shimmer placeholders |
| **Loaded (with data)** | API returns feed with ≥1 post | Safety banner → Trust level picker → Location chips → Post cards |
| **Empty (minor)** | No friends at location | "None of your friends have posted here yet" |
| **Empty (adult)** | No posts at selected trust level | CTA to expand trust level |
| **Error (network)** | Request fails or times out | Retry-able error state |
| **Error (location timeout)** | GPS fix takes >10s | Falls back to approximate area |

### Trust Level Picker (in feed)

Horizontal segmented control showing available trust levels:
- **Friends Only** (default for all users)
- **Friends of Friends** (hidden for minors)
- **Everyone** (hidden for minors and new accounts)

### Safety Banner

Shown when trust level > friends:
```
🛡️ Safety protections active
   2h delay • area-level location
```

### Post Cards in Nearby

Each post card includes a **relationship indicator**:
- 🟢 "Friend" — green checkmark
- 🟠 "3 mutual friends" — orange indicator with count
- ⏰ "Posted 2h ago" — time delay indicator for stranger content

Each post has a **contextual menu** (three-dot → Report / Block):
- Report reasons: harassment, inappropriate, spam, safety, other
- Block: immediate removal from feed + confirmation dialog

### Nearby Privacy Settings

Accessible from Profile → Settings → Nearby Privacy:
- Toggle: "Appear in Nearby feeds" (default: OFF)
- Picker: "Who can see me" (friends / FoF / everyone)
- Info card explaining safety protections
- Nuclear button: "Remove me from all Nearby feeds"

---

## Data Model / API Contract

### Models

```
User {
    id: UUID,
    username: String,
    displayName: String,
    avatarURL: URL,
    isFriend: Bool,
    mutualFriendCount: Int
}

Post {
    id: UUID,
    author: User,
    frontImageURL: URL,
    backImageURL: URL,
    caption: String?,
    location: String?,
    postedAt: Date,
    lateBy: TimeInterval?,
    reactions: [Reaction],
    commentCount: Int,
    relationshipToViewer: TrustLevel,
    visibleAt: Date?
}

Location {
    id: UUID,
    name: String,
    imageURL: URL,
    coordinate: { lat: Double, lng: Double },
    area: String,
    walkingMinutes: Int,
    peopleCount: Int?,
    friendCount: Int,
    friendsOfFriendsCount: Int
}

NearbyVisibilitySettings {
    isVisibleInNearby: Bool,
    visibilityLevel: TrustLevel,
    showExactLocation: Bool
}

PaginatedResponse<T> {
    items: [T],
    nextCursor: String?,
    hasMore: Bool
}
```

### API Endpoints

| Endpoint | Method | Params | Response | Notes |
|---|---|---|---|---|
| `GET /location/feed` | GET | `locationId`, `trustLevel`, `cursor` | `PaginatedResponse<Post>` | Server applies safety delays + filters |
| `GET /location/nearby` | GET | `lat`, `lng` | `[Location]` | Coordinates pre-fuzzed client-side |
| `POST /posts/:id/report` | POST | `reason` | 200 OK | Rate-limited: 10/hour |
| `POST /users/:id/block` | POST | — | 200 OK | Immediate, reversible |
| `PUT /me/nearby-visibility` | PUT | `NearbyVisibilitySettings` | 200 OK | Updates visibility preferences |
| `GET /feed/friends` | GET | — | `[Post]` | Friend posts, reverse-chronological |
| `GET /feed/fof` | GET | — | `[Post]` | Friends-of-friends posts |

> All endpoints require `Authorization: Bearer <token>`. Rate limiting returns 429 with `Retry-After` header.

### State Management & Architecture

```
DependencyContainer (@Observable @MainActor)
├── apiClient: LocationAPIClient (protocol — swappable for tests/mock/prod)
├── locationManager: LocationPermissionManager
├── safetyService: SafetyService
└── currentUserProfile: UserProfile

LocationFeedViewModel (@Observable @MainActor)
├── feedState: LoadingState<[Post]>
├── nearbyLocations: [Location]
├── currentLocation: Location?
├── selectedTrustLevel: TrustLevel
├── safetyInfo: LocationSafetyInfo?
└── Pagination: cursor + hasMore + loadMoreIfNeeded()

SafetyService (@Observable @MainActor)
├── maxAllowedTrustLevel (computed from user profile)
├── filterPostsForSafety([Post]) → [Post]
├── canViewPost(Post) → Bool
└── canViewProfile() → Bool (rate-limited)
```

**Dependency Injection**: All services injected via `DependencyContainer`, not singletons. Enables:
- Unit testing with mock services
- SwiftUI previews with controlled state
- Feature flag toggling at the container level

---

## Edge Cases & Error Handling

| Edge Case | Handling |
|---|---|
| **Location permission revoked mid-session** | View reactively switches to denied state |
| **GPS accuracy > 5km** | Falls back to default coordinate; subtle indicator |
| **GPS timeout (>10s)** | Falls back with "Using approximate location" banner |
| **Network failure on feed** | Error state with retry; existing content preserved on pagination failure |
| **Network failure on nearby locations** | Chips hidden; feed still shows current location |
| **Empty location (no posts)** | Age-appropriate empty state with contextual CTA |
| **Minor attempts to view stranger content** | Trust level picker doesn't show "Everyone" option |
| **Rate-limited profile views** | Silently blocked after 30/hour |
| **Reported post** | Removed from local feed immediately |
| **Blocked user** | All their posts removed from feed |
| **User opts out of visibility** | Immediately removed from all Nearby feeds |
| **Rapid trust level switching** | Previous request cancelled via Task cancellation |
| **Pagination with trust level change** | Cursor reset; feed reloads from beginning |
