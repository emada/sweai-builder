# Definition of done

A feature is not done because an agent says it is done.

A feature is done only when:

- acceptance criteria are demonstrated;
- relevant tests pass;
- mandatory gates pass;
- mandatory gates have current negative-probe evidence that they inspect the intended scope or a named exception with recorded human risk acceptance under `contract:02-quality/04-control-effectiveness.md`;
- security and privacy impact is assessed;
- architectural boundaries remain valid;
- the actual current-head diff received a specialized Claude semantic review in a fresh context;
- the Claude reviewer returned `PASS` for the current head;
- every finding from the Claude reviewer and any optional provider reviewer has a recorded disposition;
- all valid blocking findings are fixed and regression evidence exists;
- all addressed or disproven review conversations are resolved;
- the final review applies to the current head rather than an obsolete commit;
- committed and provider-published engineering artifacts are in English, except approved localized product copy;
- SWEAI Builder is a reachable pinned mode-`160000` submodule at `.ai-engineering` rather than a symbolic link, a vendored copy, or a product-owned `.bootstrap/`;
- required documentation is updated;
- the change is deployable;
- no alternate path bypasses required production gates;
- observable outcome evidence exists;
- a human approves integration.
