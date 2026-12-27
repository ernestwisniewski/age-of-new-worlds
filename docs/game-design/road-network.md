# Road networks

Use a worker to build a continuous line of roads between two of your city
centers. Start and finish on tiles next to the centers. A road can share a
tile with a farm or mine. Your cities join the roads around them, but two
adjacent cities alone earn no bonus.

Each city with a link to another city earns **+1 gold per turn** after
modifiers and adds **+1 unit supply capacity** before the map limit.
Each city counts once. Three cities connected in a loop earn three gold
per turn, even when your empire has reached the map's
[supply limit](../../engine/crates/aonw_engine/src/production/supply.rs).

## Checking your roads

Open **Empire** > **Economy** and expand **Road network**. Compare each
city's contribution with the total before the supply cap. Select a city
name or the coordinates of a visible blockade to find it on the map.

- **Gold lines** show roads in a network linking at least two of your
  cities. Only operational roads you built count. A segment in visible
  territory controlled by a known foreign city cannot carry the link.
- **Red bars** mark a road occupied by a visible land combat unit belonging
  to a player at war with you. The blockade ends when the unit leaves,
  falls out of sight or peace returns. A second route can keep your cities
  connected throughout a blockade.

You can see your own roads through fog. Other players' roads appear only
in sight and never show their network status. Hidden units cannot cause a
[blockade](../../engine/crates/aonw_engine/src/road_network.rs).

## Moving on a road

A legal land step between two known operational road tiles or between a
road and a city center costs **half a movement point** in either direction.
Even an isolated road can save movement. A blockade interrupts city
traffic while leaving the [movement cost](../../engine/crates/aonw_engine/src/movement/cost.rs)
unchanged. Terrain and units can still block entry. Ships and aircraft
receive no road discount.
