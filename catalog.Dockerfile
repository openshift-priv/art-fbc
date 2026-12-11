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
LABEL com.redhat.art.name=acm-fbc-unified
LABEL com.redhat.art.nvr=acm-fbc-unified-5.0-20261211164656949553.ocp5.0
ENV __doozer_group=acm-2.17
ENV __doozer_version=5.0
ENV __doozer_release=20261211164656949553.ocp5.0
ENV __doozer_bundle_nvrs=acm-multiclusterhub-operator-metadata-container-2.17.6.202612090716.p2.ga77981e.assembly.stream.el9-1,acm-multiclusterhub-operator-metadata-container-5.0.0.202612090724.p2.g0242bfa.assembly.stream.el9-1
