# Stillwater

A fishing game across three waters, built with [Sindri](https://github.com/vardirhq/sindri-engine).

[Play in a WebGPU browser](https://vardirhq.github.io/stillwater/)

![Pineglass Lake at sunset](docs/lake.webp)

## Fishing

Tap the water to aim and cast, or use the arrow keys and Space. When the ring around the float turns gold, tap or press Space once to double the sale. This pulse is optional. Wait for the float to dip, then tap or press Space to hook the fish. Hold to reel and release before the tension bar fills. Hook within half a second for a head start. When a fish runs, ease off and let it take line. Big fish fight harder, and each catch in a row adds a 25% coin bonus, up to +100%. A fish can escape if you take too long.

Try the shallows for perch and bass, open water for trout, and the far shore for pike. Golden koi appear near the far shore within two game hours of dawn or dusk. A day lasts four minutes.

The turquoise halo moves across the water. Cast inside it for a faster bite and 15 extra coins if you land the fish. During a run, release the reel and tap the side of the water marked by the arrow, or press the matching arrow key. A successful counter ends the run, relieves tension and reels in 24% of the line. You get one attempt per run.

## Build a fishing empire

Open **Upgrades** or press **U**. Use the shop arrows or Left and Right to visit ten departments. Buy one level at a time or toggle **Buy max** to preview how many levels you can afford and their combined price. A green offer is affordable. You can buy 1,122 levels across 40 upgrades, in addition to the rod in Tackle.

- **Start with four quick hauls.** Tap Haul or press Space repeatedly to earn 1 + 2 + 3 + 4 coins. That buys an Otter Crew earning one coin per second. Keep each tap within 1.25 seconds of the last to build your combo.
- **Automate the dock.** Fleet and Deep Space workers earn coins while the game is open, including in menus. Coin Magnet adds a share of that income to each haul. Time Machine adds seconds of income to each fish sale.
- **Catch a Titan.** Every fifth fish has a shadow, maximum size, extra strain and more frequent runs. It pays five times the normal sale before upgrades. A missed Titan returns on the next cast. Landing one starts a 30-second gold rush with triple fleet income and triple haul rewards. The timer runs in menus.
- **Stack multipliers.** Pair a timed pulse with a Titan and a Treasure Map double sale for 20× before streaks, tourism bonuses and Big Bang. Each Big Bang level doubles fleet production, haul power and fish sales.

Coins, purchases and journal records save locally. Combos and rushes last for the current session. There is no offline income.

## Travel

Use the destination button below the clock or press **T** between casts. All three waters are available from the start.

- **Pineglass Lake** has six species, including the elusive golden koi.
- **Starfall Sea** is home to the Comet angler. Counter its quick dashes under a ringed planet.
- **Brimstone Spa** is a volcanic pool where the Basalt puffer heats up your line. Reel in short bursts and let it cool.

The journal records personal bests for all eight species. Spend catch rewards on stronger rods in Tackle. Progress saves locally on the device.

## Development

Use the engine revision in `.sindri-engine`. Put its `sindri`, `sindri-export` and `decay-lsp` binaries on your path.

```sh
sindri project check
decay-lsp --check .
tests/play.sh
sindri render capture --size 1280x720 --steps 'wait:0.2' --out lake.png
```

Edit the gameplay in `assets/scripts/lake.decay`, the interface in `assets/ui/lake.weave`, and the sprite shaders in `assets/shaders`. The same sky function draws the distant scene and the reflection rays. Wind bends pine branches and reed tips while their roots stay fixed.

Run `python3 tools/scene.py` after changing the scene generator. Run `python3 tools/sounds.py` to regenerate sound effects. Both use the Python standard library. The browser build uses the engine's WebAssembly player.
