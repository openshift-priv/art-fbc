# The builder image is expected to contain
# /bin/opm (with serve subcommand)
FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.19 as builder

# Copy FBC root into image at /configs and pre-populate serve cache
ADD catalog /configs
RUN ["/bin/opm", "serve", "/configs", "--cache-dir=/tmp/cache", "--cache-only"]

FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.19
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
LABEL com.redhat.art.nvr=acm-fbc-unified-4.19-20261215133110761793.ocp4.19
ENV __doozer_group=acm-2.13
ENV __doozer_version=4.19
ENV __doozer_release=20261215133110761793.ocp4.19
ENV __doozer_bundle_nvrs=acm-multiclusterhub-operator-metadata-container-2.13.16.202612141812.p2.g2eaaad5.assembly.stream.el9-1,acm-multiclusterhub-operator-metadata-container-2.14.8.202612141411.p2.gf3c8415.assembly.stream.el9-1,acm-multiclusterhub-operator-metadata-container-2.15.0.202612142012.p2.gf1abbb1.assembly.stream.el9-1,acm-multiclusterhub-operator-metadata-container-2.16.8.202612141512.p2.gc9f865f.assembly.stream.el9-1,acm-multiclusterhub-operator-metadata-container-2.17.6.202612141512.p2.ga77981e.assembly.stream.el9-1
