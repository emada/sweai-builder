# External service readiness

Resolve third-party service constraints before unattended implementation, not at the slice that first needs production access.

## Discovery procedure

After reading `GOAL.md`, enumerate every external API, data source, model provider, hosted service, and integration. For each service:

1. verify current terms and usage tiers from an official provider source;
2. distinguish development, preview, and production eligibility;
3. identify authentication, rate limits, quotas, availability expectations, data handling, licensing, and attribution obligations;
4. identify whether the credential is public, restricted, or secret and where it may safely execute;
5. record current and potential cost without assuming a free tier is suitable for production;
6. identify one-time human consent, billing, supporter, subscription, or credential actions;
7. decide whether unresolved access blocks implementation, preview, acceptance, or production release.

Record the decision in `SPEC.md` and the authorization in `EXECUTION.md` during the initial discovery checkpoint.

## Deferred production access

An unresolved production credential may remain open only when development and preview can proceed safely without it. Record the exact blocked release boundary. Continue unrelated work without repeating the question, then stop at the planned human release checkpoint if the credential is still unavailable.

Do not weaken terms compliance or silently reinterpret a test key as a production key to keep an autonomous run moving.

## Procurement boundary

A monetary ceiling authorizes metered consumption only for services and plans already named and approved by the human. It does not authorize an agent to:

- accept new paid terms;
- begin a trial that automatically becomes paid;
- enter or change billing information;
- become a supporter or purchase an API key;
- buy or upgrade a subscription;
- create any recurring financial commitment.

The human performs each procurement action explicitly. The agent may prepare instructions and verify the resulting access read-only.
