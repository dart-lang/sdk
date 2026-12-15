# Source Map v3 and ECMA-426 Scopes Support

This directory contains format-specific codecs and emitters for Source Map v3
and the ECMA-426 Scopes extension, separated from the format-agnostic debug info
model in `lib/src/`.

Specification:

-   ECMA-426 Source Map format: https://tc39.es/ecma426/
-   Scopes proposal: https://tc39.es/ecma426/branch/proposal-scopes/

## Overview

The codecs (`vlq.dart`, `mappings.dart`, `source_map.dart`, and the encoders and
constants) are standalone format layers with no dependencies on the debug info
model in `lib/src/`. The emitter (`source_map_emitter.dart`) bridges module
analysis and walkers in `lib/src/module_analysis.dart` to those encoders to
produce Source Map v3 JSON.
