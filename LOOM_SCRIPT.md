# Loom Video Script (~5 minutes)

## Intro (30s)

Hey! I'm Nika, and for this case study I built a feature called Nearby — a location-aware feed that shows you what people around you are posting in real time. The idea is simple: when you walk into your gym, your coworking space, or your campus, you can see what other people at that exact spot are sharing right now. It gives users a second reason to open the app every day — not just the daily notification, but genuine curiosity about the people around them.

## Product Rationale (1 min)

So why Nearby? The core problem I identified is that today, once you check your friends' posts after the daily notification, there's not much pulling you back into the app until the next day. Nearby changes that by tying the app to physical locations you already visit repeatedly.

The retention lever here is habit formation through FOMO. You arrive at your gym, you see "14 people posted here today" — you're naturally curious. What are they doing? Who else is here? That curiosity is what drives the re-engagement loop. And because you go to the same places every day — your office, your gym, your favorite cafe — each visit becomes a trigger to check the Nearby tab.

I intentionally designed this to work with strangers, not just friends. Sharing a physical space creates implicit trust — it feels natural to see what someone at your coworking space is up to, even if you don't know them. This expands the content universe beyond your friend graph, which is critical for retention.

## Design Walkthrough (1 min)

Let me walk you through the user experience. The Nearby tab lives right here in the existing feed filter — between My Friends and Friends of Friends. I made a deliberate choice not to add a new root tab. Keeping it in the feed keeps the app minimal and puts Nearby where users already consume content.

When you tap Nearby for the first time, you get a location permission prompt — foreground only, no background tracking. Once granted, you see your current location identified at the top, with a horizontal row of nearby location chips showing how many people posted at each spot.

Tapping your current location loads a feed of posts from people at that place. You can scroll through, react with emojis, or tap another location chip to explore other spots nearby. When you switch locations, the feed auto-scrolls to the top so you know you're looking at fresh content. Re-tapping the same tab also scrolls to top — standard iOS behavior.

## Technical Choices (1.5 min)

On the technical side, a few key decisions worth calling out.

First, I reused existing components wherever possible. The Nearby feed uses the same PostCardView, the same CachedAsyncImage, the same LoadingState pattern as the rest of the app. This keeps the codebase consistent and means the feature feels native, not bolted on.

Second, and this was a big one — no background location. I know it might seem like background tracking would make this feature more powerful, but I went the opposite direction intentionally. iOS heavily throttles background location, especially indoors where GPS is unreliable. The places where Nearby matters most — gyms, offices, coworking spaces — are exactly where indoor GPS falls apart. By requiring the user to actively open the Nearby tab, we get accurate Wi-Fi-based positioning and the feature actually works reliably.

There's also a privacy angle. Users don't trust social media apps that track them in the background. Foreground-only permission has a much higher grant rate, and it's an honest contract with the user — we only know where you are when you choose to show us.

For the location data itself, I'm assuming locations are manually curated and geofenced per city — each one has a name, coordinates, and a radius. This is a quality-over-quantity approach. Every location in the list is a real, recognizable place, not a random GPS pin. The people counts are computed server-side based on recent post activity.

## Limitations & What's Next (30s)

A few things I didn't get to that I'd build next. Right now you can see the count of people at a location but not who they are. I'd add a stories-like row at the top showing profile images of active users — that adds a social discovery layer. I'd also surface when your friends are at the same location, which bridges the Nearby and My Friends experiences and adds social obligation as a retention lever.

## Closing (15s)

To sum it up — Nearby turns every recurring location into a daily reason to open the app. It creates FOMO through proximity, expands content beyond the friend graph, and respects user privacy by design. I think it's a natural extension of what makes the app special — authentic, spontaneous moments — just anchored to the places you go every day. Thanks for watching!
