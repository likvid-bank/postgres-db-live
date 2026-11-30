# Postgres DB building block

This repository holds a meshStack building block of the Likvid Bank platform team. `sketch.png`
shows what it does.

## How the platform team builds a building block

Read https://docs.meshcloud.io/llms.txt first. Work without asking questions.

1. Write the building block code in `buildingblock/`. Commit and push it.
2. Write the definition as OpenTofu code in `definition/`, with the resource
   `meshstack_building_block_definition`. Create it as a draft and pin the pushed commit.
   Write the commit SHA into the definition code. Commit and push it.
3. Give the runs their identity: add the definition's UUID to the input
   `federated_building_block_definitions` of the block "Postgres DB Demo Identity Federation",
   and wait for its run.
4. Test the draft with one order into the project `pg-test`. The work is done when the Secret
   `postgres` in the namespace `devops-platform-pg-test` has its keys. Show them.

Release a definition only when you are asked to. Do not import or change other definitions.
The presenter may release a version in meshPanel while you work. Then your next draft apply
creates the next version.

## meshStack

- The meshStack API URL is `https://federation.demo.meshcloud.io`.
- The workspace is `devops-platform`. It owns the definition.
- The CLI profile is `likvid-bank-demo`.
- Pass `-w devops-platform` to `meshstack`. Do not set `MESHSTACK_WORKSPACE`: the CLI then
  prints a warning on stdout.
- The installed `meshstack` CLI is v0.11.0. Its `meshstack bb wait <uuid>` needs
  `--before <file>`; run `meshstack bb wait --help` before you use it.
- The building block runner has the UUID `98520496-627d-43e6-82da-ce499179ff3f`.
- The definition uses OpenTofu version `1.12.5`.
- The runner clones this repository, `https://github.com/likvid-bank/postgres-db-live`, without
  credentials.
- Declare no state backend in the building block code. meshStack adds its own HTTP backend to a
  run.

## Landing zones

- The landing zones are `ske-namespace-dev` and `ske-namespace-prod`.
- Both belong to the platform `ske-namespace.sovereign`, which has the UUID
  `2429ae41-021f-48ea-bae9-20f1c1ef0301`.

## Shared PostgreSQL instances

- The shared instances are in the STACKIT project `e6b5a5ef-6207-4eb2-94b8-be843e057999`.
- The landing zone `ske-namespace-dev` uses the instance `c9b57beb-f726-42cd-8c3a-1047b3ca96d4`.
- The landing zone `ske-namespace-prod` uses the instance `b5f0614d-6cff-4682-9778-0deab031d2e0`.
- Only clients inside the SKE cluster reach the instances.
- The module that creates a database and its owner is
  `modules/stackit/postgres/buildingblock/modules/database` of
  `https://github.com/meshcloud/meshstack-hub`. Use it at the commit
  `865da316ac07c76c5a65b633a07cc53097a8cdc9`.
- The database and its owner are both named `<workspace>_<project>`, with `-` replaced by `_`.
- The Secret goes into the tenant's namespace; the input `PLATFORM_TENANT_ID` gives its name.
- The input `enable_audit` has no effect yet. The code declares it and does nothing with it.

## SKE cluster

- The cluster is in the STACKIT project `47787660-94b9-4fb6-8bf7-53a90c41b26a`.
- The cluster name is `starterkit`, and so is its kubectl context.
- The region is `eu01`.
- A run gets a short-lived kubeconfig for the cluster from the STACKIT provider, version
  `0.113.0` or later. The ephemeral resource `stackit_ske_kubeconfig` needs
  `experiments = ["ske"]` in the `stackit` provider block.
- Jobs of the platform team run in the namespace `devops-platform-shared-postgres`.
- That namespace has a ResourceQuota, so a pod without CPU and memory requests and limits
  never starts.

## Run identity

- The runs act as the STACKIT service account `ske-namespace-kt6i2pi8@sa.stackit.cloud`.
- The definition needs three static inputs that are environment variables:
  - `STACKIT_SERVICE_ACCOUNT_EMAIL` is `ske-namespace-kt6i2pi8@sa.stackit.cloud`.
  - `STACKIT_USE_OIDC` is `"1"`.
  - `STACKIT_FEDERATED_TOKEN_FILE` is `/var/run/secrets/workload-identity/azure/token`.
- The building block "Postgres DB Demo Identity Federation" has the UUID
  `0f4269f8-e4f5-4796-b3c4-4082a84b0064`. Its input `federated_building_block_definitions` is a
  JSON list of definition UUIDs. A definition in this list runs as the service account.

## Test project

- The test project is `pg-test` in the workspace `devops-platform`.
- Its tenant on `ske-namespace-dev` has the UUID `fd7cfc3d-0130-4431-9f07-016456be8b1c`.
