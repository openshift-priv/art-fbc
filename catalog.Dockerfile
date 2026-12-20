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
ENV __doozer_group=cert-manager-1.20
ENV __doozer_key=cert-manager-operator
ENV __doozer_version=1.20.0
ENV __doozer_release=20261220054023.ocp4.19
ENV __doozer_bundle_nvrs=cert-manager-operator-metadata-container-1.20.0.202612200507.p2.g1b03ae6.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/cert-manager-operator
LABEL io.openshift.build.commit.id=1b03ae6e31afc02e4e3bdce7cf1049b29559d312
LABEL com.redhat.art.name=cert-manager-operator-fbc
LABEL com.redhat.art.nvr=cert-manager-operator-fbc-1.20.0-20261220054023.ocp4.19
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/cert-manager/cert-manager-operator-bundle@sha256:3c1e20d6e994dad67fe7b45ee010835d8fa3b6a5e10239bc469eb1a58f8fb366
LABEL com.redhat.art.private-fixes=false
