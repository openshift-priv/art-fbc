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
ENV __doozer_group=external-secrets-1.1
ENV __doozer_key=external-secrets-operator
ENV __doozer_version=1.1.2
ENV __doozer_release=20261202010135.ocp4.20
ENV __doozer_bundle_nvrs=external-secrets-operator-metadata-container-1.1.2.202612012301.p2.g8d0c168.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/external-secrets-operator
LABEL io.openshift.build.commit.id=8d0c168f09ac5c4f4b46128dbb02b04e604a083e
LABEL com.redhat.art.name=external-secrets-operator-fbc
LABEL com.redhat.art.nvr=external-secrets-operator-fbc-1.1.2-20261202010135.ocp4.20
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/external-secrets-operator/external-secrets-operator-bundle@sha256:30a53ce63b2daa52b7b5913d4c23f2478355dca159f14af7d3f4a8abda0b9cc7
