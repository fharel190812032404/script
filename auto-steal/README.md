# Auto Steal feature (for your own Roblox place)

1. Open your place in Roblox Studio.
2. **ServerScriptService** > Insert Object > **Script**, name it `AutoStealServer`, paste `AutoStealServer.lua`.
3. **StarterPlayer > StarterPlayerScripts** > Insert Object > **LocalScript**, name it `AutoStealButton`, paste `AutoStealButton.lua`.
4. Tag your eggs: select every egg (Part or Model) > Properties > Tags > add `StealableEgg`.
   (Or change `EGG_TAG` at the top of the server script to whatever you use.)
5. Optional: tag your "Zona Aman" safe-zone parts with `SafeZone` so auto steal pauses there.
6. Optional: set `GAMEPASS_ID` to a gamepass id to make it a paid perk (0 = free for everyone).
7. Press Play, click the **Auto Steal** button, walk near a creature's egg: it jumps onto your back.

Hook points: put your score / creature-chase code in `onEggStolen`, and call `releaseEggs(player)`
from your base-delivery code when the player drops eggs off.
