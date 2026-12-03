# The builder image is expected to contain
# /bin/opm (with serve subcommand)
FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.16 as builder

# Copy FBC root into image at /configs and pre-populate serve cache
ADD catalog /configs
RUN ["/bin/opm", "serve", "/configs", "--cache-dir=/tmp/cache", "--cache-only"]

FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.16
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
LABEL com.redhat.art.nvr=quay-fbc-unified-4.16-20261203190401393798.ocp4.16
ENV __doozer_group=quay-3.16
ENV __doozer_version=4.16
ENV __doozer_release=20261203190401393798.ocp4.16
ENV __doozer_bundle_nvrs=container-security-operator-metadata-container-3.16.8.202612020016.p2.g637eecb.assembly.stream.el9-1,container-security-operator-metadata-container-3.18.4.202611240123.p2.gefe7a2b.assembly.stream.el9-1,quay-bridge-operator-metadata-container-3.16.8.202612022123.p2.g7191aa2.assembly.stream.el9-1,quay-bridge-operator-metadata-container-3.18.4.202611240123.p2.gd512ca6.assembly.stream.el9-1,quay-operator-metadata-container-3.16.8.202612022226.p2.g1ff4b6a.assembly.stream.el9-1,quay-operator-metadata-container-3.18.4.202611240123.p2.g7ec3a42.assembly.stream.el9-1
