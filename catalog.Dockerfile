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
ENV __doozer_key=clusterresourceoverride-operator
ENV __doozer_version=5.1.0
ENV __doozer_release=20261214132950
ENV __doozer_bundle_nvrs=ose-clusterresourceoverride-operator-metadata-container-v5.1.0.202612051355.p2.g6ecc223.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/cluster-resource-override-admission-operator
LABEL io.openshift.build.commit.id=6ecc223fbc739bb2e0450be9f1af6dbd50ef5935
LABEL com.redhat.art.name=clusterresourceoverride-operator-fbc
LABEL com.redhat.art.nvr=clusterresourceoverride-operator-fbc-5.1.0-20261214132950
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/openshift5/ose-clusterresourceoverride-operator-bundle@sha256:e4dc9db1a7f322863ac4a6f0bd7905b9470e79f30b30ef89b6018146c5f1120d
LABEL com.redhat.art.private-fixes=false
