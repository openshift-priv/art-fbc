# The builder image is expected to contain
# /bin/opm (with serve subcommand)
FROM registry.redhat.io/openshift5/ose-operator-registry-rhel9:v5.0 as builder

# Copy FBC root into image at /configs and pre-populate serve cache
ADD catalog /configs
RUN ["/bin/opm", "serve", "/configs", "--cache-dir=/tmp/cache", "--cache-only"]

FROM registry.redhat.io/openshift5/ose-operator-registry-rhel9:v5.0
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
LABEL com.redhat.art.name=mta-fbc-unified
LABEL com.redhat.art.nvr=mta-fbc-unified-5.0-20261217171048111630.ocp5.0
ENV __doozer_group=mta-8.3
ENV __doozer_version=5.0
ENV __doozer_release=20261217171048111630.ocp5.0
ENV __doozer_bundle_nvrs=mta-operator-metadata-container-8.3.5.202612161612.p2.gbc736cc.assembly.stream.el9-2
