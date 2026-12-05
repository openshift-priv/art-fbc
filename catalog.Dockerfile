# The builder image is expected to contain
# /bin/opm (with serve subcommand)
FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.22 as builder

# Copy FBC root into image at /configs and pre-populate serve cache
ADD catalog /configs
RUN ["/bin/opm", "serve", "/configs", "--cache-dir=/tmp/cache", "--cache-only"]

FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.22
# The base image is expected to contain
# /bin/opm (with serve subcommand) and /bin/grpc_health_probe

# Configure the entrypoint and command
ENTRYPOINT ["/bin/opm"]
CMD ["serve", "/configs", "--cache-dir=/tmp/cache"]

COPY --from=builder /configs /configs
COPY --from=builder /tmp/cache /tmp/cache

# Set FBC-specific label for the location of the FBC root directory
# in the image
LABEL operators.operatorframework.io.index.configs.v1=/configs
LABEL com.redhat.art.name=quay-fbc-unified
LABEL com.redhat.art.nvr=quay-fbc-unified-4.22-20261205053405655569.ocp4.22
ENV __doozer_group=quay-3.10
ENV __doozer_version=4.22
ENV __doozer_release=20261205053405655569.ocp4.22
ENV __doozer_bundle_nvrs=container-security-operator-metadata-container-3.10.29.202612022202.p2.gff0e7ff.assembly.stream.el8-1,container-security-operator-metadata-container-3.12.25.202612031903.p2.g3a5e7d0.assembly.stream.el8-1,container-security-operator-metadata-container-3.9.29.202612031903.p2.gc330d30.assembly.stream.el8-1,quay-bridge-operator-metadata-container-3.10.29.202612022202.p2.gd1f9a8d.assembly.stream.el8-1,quay-bridge-operator-metadata-container-3.12.25.202612031903.p2.gf5eaea2.assembly.stream.el8-1,quay-bridge-operator-metadata-container-3.9.29.202612031903.p2.g5ee6ee2.assembly.stream.el8-1,quay-operator-metadata-container-3.10.29.202612031711.p2.ga238bb9.assembly.stream.el8-1,quay-operator-metadata-container-3.12.25.202612031903.p2.g1cbf7a5.assembly.stream.el8-1,quay-operator-metadata-container-3.9.29.202612031903.p2.gfe5cc35.assembly.stream.el8-1
