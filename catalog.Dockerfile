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
ENV __doozer_key=cluster-nfd-operator
ENV __doozer_version=5.2.0
ENV __doozer_release=20261217160247
ENV __doozer_bundle_nvrs=cluster-nfd-operator-metadata-container-v5.2.0.202612151355.p2.ga8fa2b3.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/cluster-nfd-operator
LABEL io.openshift.build.commit.id=a8fa2b365d26525deb10098762d3c2ec6d234957
LABEL com.redhat.art.name=cluster-nfd-operator-fbc
LABEL com.redhat.art.nvr=cluster-nfd-operator-fbc-5.2.0-20261217160247
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/openshift5/ose-cluster-nfd-operator-bundle@sha256:bcb043694cb5af4e0aa652f3b39997240f8865b18ba35aabc5d7f7b8a2748a76
LABEL com.redhat.art.private-fixes=false
