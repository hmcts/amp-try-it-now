# Contracts

`try-it-now-sandbox.openapi.yml` is this engine's own discovery endpoint. It is hand-written here,
and it must track `ScenariosController`.

The contract of each API a sandbox demonstrates is not kept here. Terraform reads it from the
API's own `api-cp-*` repository at the release tag pinned in `../apim/contracts.tf`, and APIM
merges it with the sandbox contract into a single published API, so a consumer sees the sandbox
plumbing and the real shape together rather than two half-APIs. See `../apim/README.md`.

## The sandbox contract describes this engine, not try-slc

try-slc has a file of the same shape, and it is **not** the same document. Its `/scenarios`
response carries `howToCall`, `caseUrn`, `audience`, `issuer` and `tokenEndpoint`; this engine's
carries `api`, `title`, and scenarios keyed by `request` and `operation`. Copying try-slc's across
would publish a response shape this service does not produce.

If `ScenariosController` changes shape, this file changes with it. Nothing enforces that
automatically — the engine has no generated interface to diff against, because it deliberately has
no per-API code at all.

## Every schema here is prefixed `Sandbox`

A merge resolves a name collision by silently letting one side win, publishing a schema under a
name whose definition came from the other spec. The prefix makes that impossible by construction,
rather than something to re-verify each time an API is added. `ErrorResponse` is the obvious one:
`api-cp-refdata-courthearing-courthouses` defines it, and so does nearly every other `api-cp-*`
contract.

## Adding an API

1. Add its repository and release tag to `../apim/contracts.tf`, under the same short code.
2. Add the entry to `src/main/resources/registry/apis.yaml` and its fixtures.
3. Add a product and an API to `../apim/*.tfvars`, keyed by the same short code.
4. Register its resource app in `external-entra-id` before that environment runs `ENTRA`.

## Moving to a newer contract

Renovate raises a pull request that changes the tag in `../apim/contracts.tf` when an API
publishes a new release. The pull request's plan shows what changes in APIM for each environment.
These pull requests are not merged automatically.
