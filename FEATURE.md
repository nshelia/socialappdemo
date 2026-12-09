## 1. One-Pager Strategy

1. **Feature**: "Nearby" — a location-aware feed that extends the close-friends experience into shared physical spaces, using a progressive trust model
2. **Retention lever**: Re-engagement + habit formation. Arriving at a recurring location (gym, campus, coworking) becomes a daily trigger to open the app and see who's around
3. **Core insight**: BeReal's spontaneity works for close friends, but users lack a reason to open the app outside the daily notification window. Nearby gives them a second, location-triggered reason to come back — starting with friends, not strangers
4. **Philosophy alignment**: Nearby is NOT a stranger-discovery feature. It's "close friends, same place." The default view shows ONLY friends at your location. Broader discovery (FoF, everyone) is a progressive opt-in for adults only
5. **Safety-first design**: Face photos + location = stalking risk, especially for Gen Z. Mitigated by: 2-hour delay for stranger content, area-level (not venue) location, under-18 friends-only, opt-in visibility, one-tap block/report
6. **User need**: "Are any of my friends at this gym/café/campus right now?" — a social signal BeReal can uniquely provide because it already has face-photo + timing data
7. **Trust gradient**: Friends (default) → Friends of Friends (opt-in) → Everyone (18+, explicit opt-in, 2h delay). Each layer requires more consent from both viewer and poster
8. **Privacy-first**: No background tracking. Foreground-only. Coordinates fuzzed to 500m area. Posts auto-expire from location feeds after 24h. No persistent location history
9. **Expected impact**: +3-5pp lift on D7 retention for users who engage with Nearby at least 2x/week
10. **Strategic position**: Unlike Snap Map (real-time location sharing) or Instagram Explore (algorithmic strangers), Nearby is contextual + friend-first. It's social discovery through shared physical presence, not surveillance

---

## 2. User Journey

1. User opens the app and checks friends' posts as usual
2. User notices the "Nearby" filter tab alongside "My Friends" and "Friends of Friends"
3. First time: app requests foreground-only location permission with context: "See which friends are at your location"
4. Permission granted — app identifies the user's approximate area (e.g., "SoMa District")
5. **Default view (Friends layer)**: User sees which friends have posted from this area. "Emma posted 20 min ago at your area"
6. If user wants more: taps "Friends of Friends" trust level — sees posts from people with mutual connections. Mutual friend count shown on each post
7. Adults who explicitly opt in can see "Everyone" layer — with 2-hour delay on posts (user has left the area by then) and area-only location
8. User can react, or be inspired to post their own moment
9. **Settings**: User controls whether THEY appear in Nearby feeds for others (default: OFF for strangers, ON for friends)
10. **Retention loop**: Arriving at recurring locations triggers the "who's here?" curiosity → habitual check → posts → engagement

---

## 3. Key Metrics

| Metric | Definition | "Good" looks like |
|--------|-----------|-------------------|
| **D7 retention (Nearby users)** | % of users who return 7 days after first Nearby interaction | +3-5pp vs. control group |
| **Nearby tab open rate** | % of DAUs who open the Nearby tab per session | >15% of DAU within first month |
| **Posts at location rate** | % of Nearby users who post at least 1 location-tagged post per week | >10% of Nearby-active users |
| **Location revisit rate** | % of users who check Nearby at the same location on 2+ different days | >30% within 14 days |
| **Session depth** | Average posts viewed per Nearby session | >5 posts viewed per session |
| **Trust level escalation** | % of users who move from Friends → FoF or FoF → Everyone | Healthy: 20-30% within 2 weeks |
| **Block/report rate** | Reports per 1000 Nearby post views | Concerning if > 5/1000 |

---

## 4. Tracking Plan

| Event | Trigger | Properties |
|-------|---------|------------|
| `nearby_tab_opened` | User taps Nearby filter | `location_area`, `trust_level`, `friend_count_at_location`, `source` (feed_filter / push) |
| `nearby_permission_requested` | Permission dialog shown | `current_permission_status` |
| `nearby_permission_result` | User responds to permission prompt | `result` (granted / denied), `is_first_request` |
| `nearby_trust_level_changed` | User switches trust level | `from_level`, `to_level`, `is_minor` |
| `nearby_location_selected` | User taps a location chip | `location_id`, `is_current_location`, `friend_count`, `walking_minutes` |
| `nearby_post_viewed` | Post card enters viewport for >1s | `post_id`, `relationship_to_viewer`, `is_delayed`, `delay_hours` |
| `nearby_post_reacted` | User adds emoji reaction | `post_id`, `relationship_to_viewer`, `emoji` |
| `nearby_post_created` | User posts at a location | `location_area`, `trust_level_active`, `time_since_tab_opened` |
| `nearby_post_reported` | User reports a post | `post_id`, `reason`, `relationship_to_viewer` |
| `nearby_user_blocked` | User blocks another user | `blocked_user_id`, `relationship_to_viewer` |
| `nearby_visibility_changed` | User changes their visibility settings | `is_visible`, `visibility_level`, `previous_level` |
| `nearby_safety_banner_viewed` | Safety banner enters viewport | `trust_level`, `delay_hours` |

---

## 5. A/B Test Strategy

### Rollout Phases

- **Phase 1 — Internal dogfood (1 week)**: All employees. Validate safety controls work. Red-team the stalking scenario. Collect qualitative feedback from Trust & Safety team.
- **Phase 2 — Friends-only A/B (2 weeks)**: 5% of users in France, friends layer only. Measure if friends-at-location drives retention without ANY stranger exposure. This validates the core hypothesis safely.
- **Phase 3 — Trust gradient A/B (4 weeks)**: 10% of adult users (18+). Enable FoF + Everyone layers with all safety controls. Measure retention + safety metrics (report rate, block rate).
- **Phase 4 — Full rollout**: If Phase 3 passes guardrails, expand to 100%. Minors remain friends-only permanently.

### Experiment Setup

- **Control**: Current app experience (no Nearby tab)
- **Variant A**: Nearby tab, friends layer only (safest)
- **Variant B**: Nearby tab, full trust gradient (adults only)
- **Primary metric**: D7 retention
- **Sample size**: ~15K users per arm for 80% power to detect 2pp lift (assuming ~35% baseline D7)
- **Duration**: Minimum 6 weeks to capture D30 signal

### Guardrail Metrics

- Daily post rate (should not decrease)
- Friend feed time spent (should not decrease)
- App crash rate (should not increase)
- Location permission denial rate (monitor for user trust signals)
- **Report rate in Nearby** (should not exceed 5/1000 views)
- **Block rate in Nearby** (should not exceed 3/1000 unique users seen)
- **Under-18 exposure to stranger content** (MUST be zero — hard guardrail)

### Decision Framework

- **Ship if**: D7 retention lift >= +2pp with p<0.05, no guardrail regression >1pp, AND report/block rates within thresholds
- **Iterate if**: Engagement is high (>15% DAU) but retention lift <2pp — explore friend-focused features (friend presence, IRL meetup nudges)
- **Kill if**: <5% of DAU engage after 2 weeks, OR any safety guardrail fails, OR report rate > 5/1000
- **Escalate to Trust & Safety if**: Any pattern of stalking-like behavior detected (same user viewing same person at same location repeatedly)
