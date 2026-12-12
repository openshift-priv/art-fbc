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
LABEL com.redhat.art.name=mce-fbc-unified
LABEL com.redhat.art.nvr=mce-fbc-unified-4.16-20261212041531345997.ocp4.16
ENV __doozer_group=mce-2.6
ENV __doozer_version=4.16
ENV __doozer_release=20261212041531345997.ocp4.16
ENV __doozer_bundle_nvrs=mce-backplane-operator-metadata-container-2.6.17.202612110312.p2.g5de9128.assembly.stream.el9-1,mce-backplane-operator-metadata-container-2.8.14.202612071813.p2.g735364f.assembly.stream.el9-1,mce-backplane-operator-metadata-container-2.9.10.202612071743.p2.g6057f6a.assembly.stream.el9-1
