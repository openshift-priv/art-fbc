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
ENV __doozer_group=logging-6.7
ENV __doozer_key=loki-operator
ENV __doozer_version=6.7.3
ENV __doozer_release=20261222230230.ocp4.22
ENV __doozer_bundle_nvrs=loki-rhel9-operator-metadata-container-6.7.3.202612222108.p2.g3ca7380.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/loki-operator
LABEL io.openshift.build.commit.id=3ca7380c79ab8d29f1b72d1393ce5fc8b08d46f9
LABEL com.redhat.art.name=loki-operator-fbc
LABEL com.redhat.art.nvr=loki-operator-fbc-6.7.3-20261222230230.ocp4.22
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/openshift-logging/loki-operator-bundle@sha256:e1c865e793bbc77f768e7b310954fecd067f107bc7ad29109706083e83fc0552
LABEL com.redhat.art.private-fixes=false
