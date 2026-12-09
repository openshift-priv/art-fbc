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
ENV __doozer_release=20261209200743.ocp4.21
ENV __doozer_bundle_nvrs=external-secrets-operator-metadata-container-1.1.2.202612091733.p2.g763c78d.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/external-secrets-operator
LABEL io.openshift.build.commit.id=763c78d6532052000c2dbdabcb28bb6198602f9e
LABEL com.redhat.art.name=external-secrets-operator-fbc
LABEL com.redhat.art.nvr=external-secrets-operator-fbc-1.1.2-20261209200743.ocp4.21
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/external-secrets-operator/external-secrets-operator-bundle@sha256:10a21727af1e4e269ee62ecf868945bf4f8bf1df7199758576d31254b2c637b8
LABEL com.redhat.art.private-fixes=false
