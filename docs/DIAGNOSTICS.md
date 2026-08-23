# Diagnostics

Validation findings use stable `x12.*` codes and a one-based segment line. `x12.se.control` and `x12.iea.control` identify envelope correlation errors; count errors identify the expected structural relationship. Callers can render `Finding.message` directly or map codes to localized text.
