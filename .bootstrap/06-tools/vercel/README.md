# Vercel automation profile

Use this profile when an approved `EXECUTION.md` selects Vercel for previews or application hosting.

## Mandatory operator prerequisite

Vercel CLI must be installed and authenticated during Phase 0, before `GOAL.md` is read.

Recommended installation for the baseline Node.js environment:

```bash
npm install --global vercel@latest
vercel telemetry disable
vercel telemetry status
vercel login
vercel --version
vercel whoami
```

Use the current interactive `vercel login` device flow. Do not use deprecated provider-specific login flags. Do not store a Vercel token in repository files or print it in logs.

Disable Vercel CLI telemetry as the bootstrap privacy default and verify it before continuing:

```bash
vercel telemetry disable
vercel telemetry status
```

This writes a global Vercel CLI preference on the operator's workstation. The bootstrap explicitly authorizes this local privacy setting; it does not authorize any project, deployment, account, or billing change. Re-enable telemetry only after an explicit human request.

Global installation and interactive authentication are human actions. After authentication, agents may use the CLI only within the permissions and destinations approved in `EXECUTION.md`.

Official references:

- [Vercel CLI](https://vercel.com/docs/cli)
- [Vercel whoami](https://vercel.com/docs/cli/whoami)
- [Vercel CLI telemetry](https://vercel.com/docs/cli/about-telemetry)
- [Vercel pricing](https://vercel.com/pricing)

## Plan and cost language

- Vercel Hobby is the free plan for personal, non-commercial use. Never describe it as a paid Hobby plan.
- Verify that the approved product use fits current Hobby terms before selecting it.
- A generic cost ceiling never authorizes starting Vercel Pro, beginning a trial that converts to Pro, adding billing information, or changing plans. The human must explicitly choose and perform any such action.
- Prefer `US$0` for a personal interview or learning project when Hobby limits and terms fit. Record production as blocked if a later requirement needs a paid plan and the human has not approved it.

## Project and branch model

- Create one Vercel project per deployable application, not one project per branch.
- Keep `main` as the production branch unless the approved delivery model explicitly selects another branch.
- Treat every non-production branch and pull request as a preview deployment by default.
- An initial deployment from an empty or non-deployable `main` may fail without invalidating the repository integration. A later pull request containing the application can produce the first successful preview.
- Do not point production at a feature branch merely to avoid an expected first failed deployment.

## Existing-resource discovery

Before creating or linking anything:

1. inspect the approved Vercel account or team;
2. search for an existing project by recorded project ID, exact project name, and connected Git repository;
3. read its framework, root directory, build settings, production branch, Git integration, and recent deployments;
4. reuse and reconcile the matching project instead of creating another one.

Treat these as independent states:

- **Vercel project exists:** a provider-side project has an ID in the approved account or team;
- **Git integration exists:** that project is connected to the intended repository and can receive branch and pull-request events;
- **local directory is linked:** `.vercel/project.json` points local CLI commands at that existing project.

`vercel link` establishes local linkage. It does not by itself prove the Git repository integration exists. Conversely, a project imported from GitHub may already have Git integration even when the local directory is not linked. Verify both live. Do not create a second Vercel project to repair either missing state.

Keep `.vercel/` in `.gitignore`. Do not commit local project linkage metadata.

## Adoption flow

1. Verify `vercel whoami` and record the intended personal account or team in `EXECUTION.md`.
2. Resolve any GitHub App installation or account-consent action during the Phase 0 availability checkpoint.
3. Search for and inspect an existing matching project. Record its ID and live state when found.
4. Create a project only when no matching project exists and `EXECUTION.md` authorizes creation.
5. Link the local directory to the existing or newly authorized project only when needed. Do not treat `vercel link` as repository integration.
6. Verify or connect the approved Git repository and verify the production branch is `main`.
7. For npm projects with a committed `package-lock.json`, prefer `npm ci` as the install command unless the project documents another package manager.
8. Use the framework's deterministic build command and output directory; for the baseline Vite application, use `npm run build` and `dist`.
9. Keep environment variables empty unless the approved specification requires them. Add secrets through Vercel's environment controls, never committed `.env` files.
10. Open the first pull request, observe the real Vercel preview check and deployment context names, and add stable mandatory contexts to GitHub governance without guessing them.
11. Read project, Git connection, deployment, and environment state back through the authenticated CLI or API before claiming configuration is active.

## Production boundary

Preview authorization does not authorize production deployment. By default, the agent must not run `vercel --prod`, promote a preview, assign a production alias, change the production branch, or use an equivalent API operation.

The default production model is:

1. the agent makes the pull request green;
2. the agent stops for human merge approval;
3. the human approves and performs the protected merge to `main`;
4. Vercel may deploy that merge automatically through the verified Git integration.

That automatic provider reaction is authorized by the human merge; it is not a direct agent production deployment. Any different production model must be named explicitly in `EXECUTION.md`.
