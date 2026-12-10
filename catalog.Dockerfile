# The builder image is expected to contain
# /bin/opm (with serve subcommand)
FROM registry.redhat.io/openshift5/ose-operator-registry-rhel9:v5.1 as builder

# Copy FBC root into image at /configs and pre-populate serve cache
ADD catalog /configs
RUN ["/bin/opm", "serve", "/configs", "--cache-dir=/tmp/cache", "--cache-only"]

FROM registry.redhat.io/openshift5/ose-operator-registry-rhel9:v5.1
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
ENV __doozer_group=openshift-5.1
ENV __doozer_key=local-storage-operator
ENV __doozer_version=5.1.0
ENV __doozer_release=20261210085029
ENV __doozer_bundle_nvrs=local-storage-operator-metadata-container-v5.1.0.202612100059.p2.g8ee8d0b.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/local-storage-operator
LABEL io.openshift.build.commit.id=8ee8d0b163d4bb01a6769b77ed3406e56f6ba5de
LABEL com.redhat.art.name=local-storage-operator-fbc
LABEL com.redhat.art.nvr=local-storage-operator-fbc-5.1.0-20261210085029
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/openshift5/ose-local-storage-operator-bundle@sha256:720c7b21fbb93681513a74f016d9a85c12c6e900ee00e111cacdf290bbf3d4e1
LABEL com.redhat.art.private-fixes=false
