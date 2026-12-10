# The builder image is expected to contain
# /bin/opm (with serve subcommand)
FROM registry.redhat.io/openshift5/ose-operator-registry-rhel9:v5.2 as builder

# Copy FBC root into image at /configs and pre-populate serve cache
ADD catalog /configs
RUN ["/bin/opm", "serve", "/configs", "--cache-dir=/tmp/cache", "--cache-only"]

FROM registry.redhat.io/openshift5/ose-operator-registry-rhel9:v5.2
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
ENV __doozer_group=openshift-5.2
ENV __doozer_key=ose-support-log-gather-operator
ENV __doozer_version=5.2.0
ENV __doozer_release=20261210091727
ENV __doozer_bundle_nvrs=ose-support-log-gather-operator-bundle-container-v5.2.0.202612091708.p2.gab88df3.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/must-gather-operator
LABEL io.openshift.build.commit.id=ab88df3d6e8479fab10e4495e6ac6cf85a7d6a93
LABEL com.redhat.art.name=ose-support-log-gather-operator-fbc
LABEL com.redhat.art.nvr=ose-support-log-gather-operator-fbc-5.2.0-20261210091727
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/openshift5/ose-support-log-gather-operator-bundle@sha256:4d8dd12dd6410c6271bd4b4cf4e0c56e79a2f65a67624ad43367bcc2f6528754
LABEL com.redhat.art.private-fixes=false
