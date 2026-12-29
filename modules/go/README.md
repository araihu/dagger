# go-ci

Reusable Go verification primitives for Dagger Engine v1.0.0.

- Go 1.27.3 image pinned by digest.
- No persistent `CacheVolume`; consumers cannot accidentally share mutable PR state.
- `Test`, `Vet`, `Generate`, and `Build` accept typed Dagger inputs/outputs.
- No registry, release, deployment, or secret side effects.

Call from a consumer using a full immutable commit:

```sh
dagger -m github.com/araihu/dagger/modules/go@<40-character-commit> api call test \
  --source=.
```
