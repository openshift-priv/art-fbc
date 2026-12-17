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
ENV __doozer_group=openshift-5.0
ENV __doozer_key=pf-status-relay-operator
ENV __doozer_version=5.0.0
ENV __doozer_release=20261217081718
ENV __doozer_bundle_nvrs=pf-status-relay-operator-bundle-container-v5.0.0.202612160934.p2.ge4fa4ed.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/pf-status-relay-operator
LABEL io.openshift.build.commit.id=e4fa4ed83f8632965f7e0b126b6c90ce6f593bb4
LABEL com.redhat.art.name=pf-status-relay-operator-fbc
LABEL com.redhat.art.nvr=pf-status-relay-operator-fbc-5.0.0-20261217081718
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/openshift5/pf-status-relay-operator-bundle@sha256:35e4219677eba99fefd9f945ccfd8f88e316c1aa774f94183b3ff908336a2f40
LABEL com.redhat.art.private-fixes=false
