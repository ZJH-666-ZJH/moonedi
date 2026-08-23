# API surface

`parse` discovers ISA delimiters and returns immutable `Interchange` segments. `validate` performs deterministic envelope checks and returns a `Validation` report. `normalize` serializes the parsed model with the original delimiters. `acknowledgement` synthesizes the supported functional-level 997 response.
