# Secrets and supply chain

## Rules

- Do not commit keys, tokens, credentials, or personal data.
- Use environment variables, a secret manager, or equivalent controls.
- Scan direct and transitive dependencies before promotion.
- Keep lockfiles and intentional versions.
- Produce component evidence, such as an SBOM, when risk justifies it.
- Enforce an approved dependency-license policy when distribution or customer obligations make it relevant.
- Review permissions granted to agents, CI, and external integrations.
- Grant agents only the tools and credentials required for the assigned task.
- Verify secret detection with correctly shaped synthetic credentials. Never use real secrets as probes.
- Do not treat a public, example, demonstration, test, or development API key as production-authorized merely because requests succeed.
- Verify the provider's current official terms, intended usage, rate limits, and production credential requirements before approving release.
