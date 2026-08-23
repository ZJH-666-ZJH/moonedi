# Candidate comparison

| Candidate | Core loop | Registry overlap | Decision |
| --- | --- | --- | --- |
| MoonEDI | X12 envelope parse, validation, 997 acknowledgement | None: no EDI segment/control-number workflow | Selected |
| MoonRoute | method/path routing | Adjacent to MoonContract HTTP contract enforcement | Rejected |
| MoonTransit | GTFS feed validation and journey analysis | Adjacent to registered timetable project | Rejected |

MoonEDI is selected because its data is delimiter-based interchange segments and its acceptance output is an EDI functional acknowledgement, not a search index, contract mock, ledger, queue, recurrence, chunk inventory, benchmark, color model, or machine toolpath.
