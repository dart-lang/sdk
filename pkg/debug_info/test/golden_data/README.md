# Source Map Golden Tests

Hand-authored Source Map v3 test fixtures for `SourceMap.toDebugJson()`.

## Layout

- `mappings/`: Source Map v3 JSON metadata and `mappings` decoding.
- `errors/`: Malformed inputs that must throw `FormatException` from
  `parseJsonString`.

Each `<name>.map` input outside `errors/` has a sibling `<name>.map.golden`
expected JSON file; files in `errors/` have no `.map.golden` file.

## Running and Updating

```sh
tools/sdks/dart-sdk/bin/dart --enable-asserts pkg/debug_info/test/golden_test.dart
```

Pass `-u` / `--update-expectations` to regenerate `.map.golden` files, or `-c` /
`--continue` to run all test cases before reporting failures.
