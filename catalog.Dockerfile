# The builder image is expected to contain
# /bin/opm (with serve subcommand)
FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.21 as builder

# Copy FBC root into image at /configs and pre-populate serve cache
ADD catalog /configs
RUN ["/bin/opm", "serve", "/configs", "--cache-dir=/tmp/cache", "--cache-only"]

FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.21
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
ENV __doozer_release=20261222181753.ocp4.21
ENV __doozer_bundle_nvrs=external-secrets-operator-metadata-container-1.1.2.202612221707.p2.ga2ea2fd.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/external-secrets-operator
LABEL io.openshift.build.commit.id=a2ea2fdacbcd0a884d0e52025b5e136b88903e65
LABEL com.redhat.art.name=external-secrets-operator-fbc
LABEL com.redhat.art.nvr=external-secrets-operator-fbc-1.1.2-20261222181753.ocp4.21
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/external-secrets-operator/external-secrets-operator-bundle@sha256:92462a3e25552d13d1bd38d127d2e5f1da2f9428dcf3d1fcc1bdd2cf26bdfe3b
LABEL com.redhat.art.private-fixes=false
