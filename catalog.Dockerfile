# The builder image is expected to contain
# /bin/opm (with serve subcommand)
FROM registry.redhat.io/openshift4/ose-operator-registry:v4.14 as builder

# Copy FBC root into image at /configs and pre-populate serve cache
ADD catalog /configs
RUN ["/bin/opm", "serve", "/configs", "--cache-dir=/tmp/cache", "--cache-only"]

FROM registry.redhat.io/openshift4/ose-operator-registry:v4.14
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
LABEL com.redhat.art.name=acm-fbc-unified
LABEL com.redhat.art.nvr=acm-fbc-unified-4.14-20261211140622764988.ocp4.14
ENV __doozer_group=acm-2.11
ENV __doozer_version=4.14
ENV __doozer_release=20261211140622764988.ocp4.14
ENV __doozer_bundle_nvrs=acm-multiclusterhub-operator-metadata-container-2.11.15.202612090924.p2.g0936395.assembly.stream.el9-1
