# Source Map Golden Tests

Hand-authored Source Map v3 and ECMA-426 Scopes test fixtures for
`SourceMap.toDebugJson()`.

## Layout

-   `mappings/`: Source Map v3 JSON metadata and `mappings` decoding.
-   `scopes/`: ECMA-426 `scopes` decoding and original scope trees.
-   `ranges/`: ECMA-426 `ranges` decoding, call sites, bindings, and combined
    maps.
-   `errors/`: Malformed inputs that must throw `FormatException` under both
    eager parsing and lazy `toDebugJson()`.

Each `<name>.map` input outside `errors/` has a sibling `<name>.map.golden`
expected JSON file; files in `errors/` have no `.map.golden` file.

## Running and Updating

```sh
tools/sdks/dart-sdk/bin/dart --enable-asserts pkg/debug_info/test/golden_test.dart
```

Pass `-u` / `--update-expectations` to regenerate `.map.golden` files, or `-c` /
`--continue` to run all test cases before reporting failures.
