# Technical Choices, Assumptions & Limitations

## Key Technical Choices

### 1. Single-tab integration over new root tab

The Nearby feature lives entirely within the existing Home feed as a filter tab (alongside "My Friends" and "Friends of Friends") rather than adding a new root tab. This keeps the app minimal and avoids fragmenting the user's attention across too many entry points. Users discover Nearby in the same place they already consume content — reducing friction and increasing adoption.

### 2. Reuse of existing components

The Nearby feed reuses the same `PostCardView`, feed layout, and `CachedAsyncImage` components used throughout the app. This ensures visual consistency, reduces development surface area, and makes the feature feel native rather than bolted on. The `LocationFeedViewModel` follows the same `LoadingState` pattern used elsewhere, so error/empty/loading states are handled identically.

### 3. Foreground-only location — no background tracking

Background location was intentionally avoided for two reasons:

- **Technical reliability**: iOS heavily throttles background location updates. GPS and radio-based positioning are inaccurate indoors (gyms, coworking spaces — exactly where this feature matters most). Wi-Fi-based positioning is more reliable but only available when the app is in the foreground. Background location would make the feature feel broken and unreliable.
- **User privacy**: Users are increasingly wary of social media apps tracking them in the background. Requesting foreground-only permission has a significantly higher grant rate than "Always Allow." This is a deliberate product choice — the user explicitly opts in by opening the Nearby tab, which builds trust.

### 4. Scroll-to-top on tab re-tap

Tapping the Nearby filter tab while already selected scrolls the feed to the top. This follows iOS convention (e.g., tapping the active tab in a tab bar) and gives users a quick way to refresh their view of the latest posts.

### 5. Auto-scroll on location chip selection

When the user taps a different location chip, the feed auto-scrolls to the top. Since the content changes entirely (new location = new posts), starting from the top avoids disorientation and signals that fresh content has loaded.

---

## Assumptions

- **Locations are manually curated and geofenced**: Each supported location is pre-configured with a name, latitude, longitude, and radius. These are scoped to specific cities or regions — when the app launches in a new market, locations are manually added for that area. This ensures quality over quantity: every location in the list is a real, recognizable place (not arbitrary GPS coordinates).
- **City-level targeting**: The system can target locations at the city level and ideally at the neighborhood level. This allows the feature to feel relevant even in early rollout stages with limited user density.
- **Server computes "people count"**: The number of people at a location is computed server-side based on recent posts, not live GPS tracking. This is a count of recent activity, not a real-time presence indicator.

---

## Limitations & Future Opportunities

### Current limitations

- **No friend presence at locations**: The app does not currently show whether your friends are at a specific location. You can see posts from strangers nearby, but there is no "your friend is here" signal.
- **No friend-specific location posts**: You cannot filter the Nearby feed to only show posts from friends at that location. All Nearby content is from the broader user base.
- **People count without identity**: Users can see how many people posted at a location but cannot view who they are (no profile list or avatars). This limits social discovery.

### Planned improvements

- **Live user stories at locations**: Add a stories-like component at the top of the Nearby feed showing profile images of users currently active at the location. This adds a social layer — you can see who is around before scrolling through posts, increasing curiosity and engagement.
- **Friend presence indicator**: Surface a badge or section when friends are at the same location ("2 friends are here"). This bridges the Nearby and My Friends experiences and adds social obligation as a retention lever.
- **Friend posts at location**: Allow filtering the Nearby feed to show only friend-created content at that location, making the feature relevant even for users who primarily care about their social circle.

---

## Product Rationale — FOMO as a Retention Mechanism

The Nearby tab is designed to create the same FOMO effect as the "My Friends" feed but anchored to physical places instead of social connections. When a user arrives at their gym and sees "14 people posted here today," the natural instinct is to check what is happening and potentially contribute.

This works because:

- **Recurring locations create daily triggers**: Users visit the same gym, office, or campus repeatedly — each visit is a potential app open
- **Stranger content is compelling in context**: Seeing what a stranger is doing at your exact location is more interesting than seeing a random stranger's post on a global feed. Shared physical space provides relevance
- **Low-pressure engagement**: Users can lurk (just browse) or participate (post/react). Both behaviors reinforce the habit of checking the Nearby tab
- **Complements the core mechanic**: The daily BeReal notification gets users to post; the Nearby tab gives them a reason to come back and browse between notifications
