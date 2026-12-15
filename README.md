# Stillwater

A fishing game across three waters, built with [Sindri](https://github.com/vardirhq/sindri-engine).

[Play in a WebGPU browser](https://vardirhq.github.io/stillwater/)

![Pineglass Lake at sunset](docs/lake.webp)

## Fishing

Tap the water to aim and cast, or use the arrow keys and Space. Wait for the float to dip, then tap or press Space to hook the fish. Hold to reel and release before the tension bar fills. Hook within half a second for a head start. When a fish runs, ease off and let it take line. Big fish fight harder, and each catch in a row adds a 25% coin bonus, up to +100%. A fish can escape if you take too long.

Try the shallows for perch and bass, open water for trout, and the far shore for pike. Golden koi appear near the far shore within two game hours of dawn or dusk. A day lasts four minutes.

The turquoise halo moves across the water. Cast inside it for a faster bite and 15 extra coins if you land the fish. During a run, release the reel and tap the side of the water marked by the arrow, or press the matching arrow key. A successful counter ends the run, relieves tension and reels in 24% of the line. You get one attempt per run.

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
