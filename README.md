# Stillwater

A fishing game on Pineglass Lake, built with [Sindri](https://github.com/vardirhq/sindri-engine).

[Play in a WebGPU browser](https://vardirhq.github.io/stillwater/)

![Pineglass Lake at sunset](docs/lake.webp)

## Fishing

Tap the water to aim and cast, or use the arrow keys and Space. Wait for the float to dip, then tap or press Space to hook the fish. Hold to reel and release before the tension bar fills. Hook within half a second for a head start. When a fish runs, ease off and let it take line. Big fish fight harder, and each catch in a row adds a 25% coin bonus, up to +100%. A fish can escape if you take too long.

Try the shallows for perch and bass, open water for trout, and the far shore for pike. Golden koi appear near the far shore within two game hours of dawn or dusk. A day lasts four minutes.

The journal records personal bests for all six species. Spend catch rewards on stronger rods in Tackle. Progress saves locally on the device.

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
