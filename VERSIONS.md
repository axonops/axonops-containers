<!--
  GENERATED FILE - DO NOT EDIT.
  Source: versions.yaml
  Regenerate: ./scripts/update-versions.sh
-->

# Current Versions

The current release of every container image and Helm chart published from this
repository. Registry data last verified **2026-10-07**.

Components are listed in deployment order: data stores, then the AxonOps
services that depend on them, then the operator images, then the Helm charts.

**Pin by digest, not by tag.** A digest is a cryptographic checksum of the exact
image; a tag is a mutable pointer that can be moved. See
[Gold Standard Security Deployment](README.md#gold-standard-security-deployment)
for the full rationale and the verification steps.

## Images

| Component | Current tag | Digest | Git tag |
|-----------|-------------|--------|---------|
| `ghcr.io/axonops/axondb-timeseries` | `5.0.8-1.4.0` | `sha256:1ae990a737d36b7c6f8eb92d6d3baf5234e5eae2a4e37fa208acd1108cad934c` | `axondb-timeseries-1.4.0` |
| `ghcr.io/axonops/axondb-search` | `3.10.0-1.7.1` | `sha256:1c420047483454ff9fcafe12c1f7143c30a19ba16466a6dfc3a2b8f0f2235094` | `axondb-search-1.7.1` |
| `ghcr.io/axonops/axondb-search-backups` | `1.2.0` | `sha256:8f6cb72748ad243a1083d9323e5170cd2b881e5bff8d12280a855faded5b439a` | `—` |
| `registry.axonops.com/axonops-public/axonops-docker/axon-server` | `2.1.0` | `sha256:13f99c319964e5072f2f55d744b292480fb60d282b03cbe7ffc6fcbaf1623087` | `—` |
| `registry.axonops.com/axonops-public/axonops-docker/axon-dash` | `2.0.39` | `sha256:4cffd1d1e724a479c8ec489299972a43e0da0eef797e7aa27aa3acf6ae28423d` | `—` |
| `registry.axonops.com/axonops-public/axonops-docker/axon-reporting` | `1.0.3` | `sha256:78dcd0bc74f900e3317db52cce3ba342d6d9d6c9224cf1ea35e1dc218195cf59` | `—` |
| `ghcr.io/axonops/axonops-schema-registry` | `0.2.1` | `sha256:352a644f75c9f6ddedbbdb8c0f9c897573edc148cea1c1b1230640681b9b9164` | `axonops-schema-registry-0.2.0-0.0.1` |
| `ghcr.io/axonops/k8ssandra/cassandra` | `5.0.9-v0.1.125-1.6.3` | `sha256:c9022f147efbca348fa78f8daf8d5afb5c611c07a86a42b7edbb42ac1ea30c15` | `k8ssandra-1.6.3` |
| `ghcr.io/axonops/cassandra/cassandra` | `5.0.9-2.0.33-1.2.3` | `sha256:2dee69a327430dcfc54a5f47cfe1e3e361ccda4635e41e7992b128b4d1826d5f` | `cassandra-1.2.3` |
| `ghcr.io/axonops/strimzi/kafka` | `1.1.0-4.3.0-2.0.32-0.1.28` | `sha256:15bb304e4d97e9de0ecc837dbc826d956048d045c012291ac9bd384b4ad0f700` | `strimzi-0.1.28` |

## Helm charts

| Chart | Version | Git tag |
|-------|---------|---------|
| `oci://ghcr.io/axonops/charts/axonops` | `1.1.28` | `helm-1.1.28` |
| `oci://ghcr.io/axonops/charts/axon-server` | `2.1.19` | `helm-1.1.28` |
| `oci://ghcr.io/axonops/charts/axon-dash` | `0.1.12` | `helm-1.1.28` |
| `oci://ghcr.io/axonops/charts/axondb-timeseries` | `0.2.0` | `helm-1.1.28` |
| `oci://ghcr.io/axonops/charts/axondb-search` | `0.3.0` | `helm-1.1.28` |

## Pinned references

Copy these straight into a compose file, manifest or Helm values file.

```
ghcr.io/axonops/axondb-timeseries@sha256:1ae990a737d36b7c6f8eb92d6d3baf5234e5eae2a4e37fa208acd1108cad934c
ghcr.io/axonops/axondb-search@sha256:1c420047483454ff9fcafe12c1f7143c30a19ba16466a6dfc3a2b8f0f2235094
ghcr.io/axonops/axondb-search-backups@sha256:8f6cb72748ad243a1083d9323e5170cd2b881e5bff8d12280a855faded5b439a
registry.axonops.com/axonops-public/axonops-docker/axon-server@sha256:13f99c319964e5072f2f55d744b292480fb60d282b03cbe7ffc6fcbaf1623087
registry.axonops.com/axonops-public/axonops-docker/axon-dash@sha256:4cffd1d1e724a479c8ec489299972a43e0da0eef797e7aa27aa3acf6ae28423d
registry.axonops.com/axonops-public/axonops-docker/axon-reporting@sha256:78dcd0bc74f900e3317db52cce3ba342d6d9d6c9224cf1ea35e1dc218195cf59
ghcr.io/axonops/axonops-schema-registry@sha256:352a644f75c9f6ddedbbdb8c0f9c897573edc148cea1c1b1230640681b9b9164
ghcr.io/axonops/k8ssandra/cassandra@sha256:c9022f147efbca348fa78f8daf8d5afb5c611c07a86a42b7edbb42ac1ea30c15
ghcr.io/axonops/cassandra/cassandra@sha256:2dee69a327430dcfc54a5f47cfe1e3e361ccda4635e41e7992b128b4d1826d5f
ghcr.io/axonops/strimzi/kafka@sha256:15bb304e4d97e9de0ecc837dbc826d956048d045c012291ac9bd384b4ad0f700
```

## Notes

- **axondb-timeseries** — The publish workflow builds one Cassandra version per run (`cassandra_dir` input). Dockerfiles exist for 5.0.6 through 5.0.9, but only the tags listed here are published.
- **axondb-search** — Dockerfiles exist for OpenSearch 3.3.2, 3.7.0, 3.8.0, 3.9.0 and 3.10.0; 1.7.1 is published for 3.10.0 only, and 3.10.0-1.7.0 is not published. 1.6.1 fixes three entrypoint bugs in how opensearch.yml is written: OPENSEARCH_DISCOVERY_TYPE is now applied, path.repo and plugins.security.disabled replace their key instead of appending to it, and the plugins.security.ssl.http delete no longer uses sed -i.
- **axondb-search-backups** — The published tag does not correspond to any `axondb-search-backups-*` git tag in this repository (the newest of those is 0.0.26) and TAG_CHANGELOG.md still lists the old `3.3.2-0.0.x` image tags. Reconcile the tagging scheme before pinning anything to this image.
- **axon-server** — Built and published outside this repository; consumed by the compose stack and the Helm charts.
- **axon-dash** — Built and published outside this repository; consumed by the compose stack and the Helm charts.
- **axon-reporting** — Built and published outside this repository. Reports v2 only, so it needs axon-server and axon-dash 2.0.39 or newer. It has to run beside axon-dash: the Helm chart runs it as a sidecar in the axon-dash Pod, and the compose stacks share axon-dash's network namespace.
- **axonops-schema-registry** — Pre-release. The published tags do not yet follow the documented `{SR_VERSION}-{CONTAINER_VERSION}` pattern, and the newest tags in the registry are feature builds (`0.4.0-mcp-phase7`), not releases.
- **k8ssandra-cassandra** — Each release publishes one tag per Cassandra version. Build 1.6.3 covers the 4.0, 4.1 and 5.0 lines listed in build_matrix, built against k8ssandra Management API v0.1.125. `current.digest` is the digest of the 5.0.9 variant only; every other Cassandra version has its own digest.
- **cassandra** — Build 1.2.3 publishes every Cassandra version listed in build_matrix, each with AxonOps agent 2.0.33, plus the floating `{cassandra}-{agent}`, `{cassandra}`, `5.0-latest` and `latest` tags. `current.digest` is the digest of the 5.0.9 variant, which `latest` and `5.0-latest` also resolve to; every other Cassandra version has its own digest.
- **strimzi-kafka** — Each build publishes one tag per operator/Kafka pair in the VERSION_MATRIX of .github/workflows/strimzi-publish-signed.yml, plus the floating `{operator}-{kafka}` and `{operator}-latest` tags. The tag must match the installed Strimzi operator; examples/STRIMZI_DEPLOYMENT.md#version-compatibility lists every supported operator and its floating tags. `current.digest` is the digest of the `current.tag` variant only.
- **chart-axonops** — Chart version comes from axonops/charts/axonops/Chart.yaml.

## Previous releases

Newest-first, per component. Full git-tag-to-image history lives in
[TAG_CHANGELOG.md](TAG_CHANGELOG.md).

- **axondb-timeseries**: `5.0.6-1.2.0`, `5.0.6-1.1.0`, `5.0.6-1.0.0`
- **axondb-search**: `3.7.0-1.6.3`, `3.7.0-1.6.2`, `3.7.0-1.6.1`, `3.7.0-1.6.0`, `3.3.2-1.5.0`, `3.3.2-1.4.0`, `3.3.2-1.3.0`, `3.3.2-1.2.0`
- **axon-server**: `2.0.40`, `2.0.39`, `2.0.38`, `2.0.37`, `2.0.36`, `2.0.35`
- **axon-dash**: `2.0.38`, `2.0.37`, `2.0.36`
- **axonops-schema-registry**: `0.2.0`, `0.1.0`, `0.0.1`
- **k8ssandra-cassandra**: `5.0.9-v0.1.125-1.6.2`, `5.0.9-v0.1.125-1.6.1`, `5.0.9-v0.1.125-1.6.0`, `5.0.8-v0.1.120-1.5.6`, `5.0.8-v0.1.120-1.5.5`, `5.0.8-v0.1.120-1.5.3`
- **cassandra**: `5.0.9-2.0.32-1.2.2`, `5.0.9-2.0.32-1.2.1`, `5.0.9-2.0.31-1.2.0`, `5.0.8-2.0.31-1.1.0`, `5.0.8-2.0.31-1.0.0`
- **strimzi-kafka**: `1.1.0-4.3.0-2.0.20-0.1.27`, `1.1.0-4.3.0-2.0.20-0.1.26`, `1.1.0-4.3.0-2.0.20-0.1.25`
- **chart-axonops**: `1.1.27`, `1.1.23`, `1.1.21`
- **chart-axon-server**: `2.1.18`, `2.1.17`, `2.1.16`, `2.1.14`
- **chart-axon-dash**: `0.1.11`, `0.1.10`
- **chart-axondb-timeseries**: `0.1.7`
- **chart-axondb-search**: `0.2.9`
