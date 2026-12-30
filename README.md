# Luoke Labs packages for Nix

```sh
nix run github:luokelabs/nix#luoke-engine -- --version
nix profile install github:luokelabs/nix#luoke-engine
```

| Package | What it installs |
|---|---|
| `luoke-engine` | The [Luoke Engine](https://github.com/luokelabs/luoke-engine) command-line executable: an on-device inference engine on MLX with an OpenAI-compatible server. Apple silicon (`aarch64-darwin`), macOS 26.2 or later. |

See the engine's [usage guide](https://github.com/luokelabs/luoke-engine/blob/main/docs/usage.md) to start serving a model.

In your own flake:

```nix
{
  inputs.luoke.url = "github:luokelabs/nix";
  # then: inputs.luoke.packages.aarch64-darwin.luoke-engine
}
```

The package installs the executable published with each release; it does not build from source, because the build needs Xcode's Metal toolchain. `sources.json` holds the version and checksum, and a workflow in this repository moves it to the latest release within the hour (`./bump.py` does the same by hand).
