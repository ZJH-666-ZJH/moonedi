# MoonEDI

MoonEDI is a deterministic MoonBit library for validating bounded ANSI X12 interchange envelopes and generating a compact 997 functional acknowledgement. It is intended for offline fixtures, integration tests, and CI checks where a trading-partner connection is undesirable.

## Scope

Supported: delimiter discovery from ISA, segment parsing, ISA/GS/ST/SE/GE/IEA ordering checks, control-number and count diagnostics, normalization, and acknowledgement synthesis. It does not implement every X12 transaction-set guide, transport protocols, partner-specific mapping, or business-field semantics.

## Example

```moonbit
let interchange = @moonedi.parse(source).unwrap()
let report = @moonedi.validate(interchange)
println(report.valid.to_string())
println(@moonedi.acknowledgement(interchange, report))
```

Use `moon test --target wasm-gc` for the 15 acceptance fixtures. The package has no runtime dependencies.

## Verification

```text
moon fmt --check
moon check --target wasm-gc --deny-warn
moon check --target wasm --deny-warn
moon check --target js --deny-warn
moon check --target native --deny-warn
moon test --target wasm-gc
```

## Design

The parser treats the fixed-width ISA envelope as the delimiter source, then emits immutable segment values. Validation is a single deterministic pass with stable `x12.*` diagnostic codes. Acknowledgements intentionally contain only the supported functional-level summary so callers can add partner-specific envelopes.

## License

Apache-2.0. See `LICENSE`, `THIRD_PARTY.md`, `AI_USAGE.md`, `SECURITY.md`, and `CONTRIBUTING.md`.
