# The builder image is expected to contain
# /bin/opm (with serve subcommand)
FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.23 as builder

# Copy FBC root into image at /configs and pre-populate serve cache
ADD catalog /configs
RUN ["/bin/opm", "serve", "/configs", "--cache-dir=/tmp/cache", "--cache-only"]

FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.23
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
ENV __doozer_version=6.7.2
ENV __doozer_release=20261218072218.ocp4.23
ENV __doozer_bundle_nvrs=loki-rhel9-operator-metadata-container-6.7.2.202612180537.p2.gecfddd4.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/loki-operator
LABEL io.openshift.build.commit.id=ecfddd4d42a6bd7d244d1d562f6d7d35b65821ae
LABEL com.redhat.art.name=loki-operator-fbc
LABEL com.redhat.art.nvr=loki-operator-fbc-6.7.2-20261218072218.ocp4.23
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/openshift-logging/loki-operator-bundle@sha256:2f01ae095079b14af483c7f66b71e609bee49c96973d55fef1409ebda92e5e7c
LABEL com.redhat.art.private-fixes=false
