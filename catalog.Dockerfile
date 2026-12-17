# The builder image is expected to contain
# /bin/opm (with serve subcommand)
FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.20 as builder

# Copy FBC root into image at /configs and pre-populate serve cache
ADD catalog /configs
RUN ["/bin/opm", "serve", "/configs", "--cache-dir=/tmp/cache", "--cache-only"]

FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.20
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
LABEL com.redhat.art.nvr=mta-fbc-unified-4.20-20261217171048244880.ocp4.20
ENV __doozer_group=mta-8.2
ENV __doozer_version=4.20
ENV __doozer_release=20261217171048244880.ocp4.20
ENV __doozer_bundle_nvrs=mta-operator-metadata-container-8.2.4.202612161602.p2.gdee0f37.assembly.stream.el9-2,mta-operator-metadata-container-8.3.5.202612161612.p2.gbc736cc.assembly.stream.el9-2
