# docker_library
This is the Git repo of the Docker "Official Image" for IvorySQL.

## Templating

Run `./apply-templates.sh` to regenerate the per-version Dockerfiles and the cluster templates.

Run `./apply-cluster-templates.sh` to regenerate only the `docker-cluster` and `k8s-cluster` outputs.

The `docker-cluster` and `k8s-cluster` directories are generated from their `*.template` files using the highest version in `versions.json` (for example, `6.0` when `4.6`, `5.6`, and `6.0` are all present). Edit the `*.template` files, not the generated Dockerfiles and YAML files.
