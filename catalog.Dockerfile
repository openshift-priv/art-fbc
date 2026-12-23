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
ENV __doozer_release=20261223195012
ENV __doozer_bundle_nvrs=cluster-nfd-operator-metadata-container-v5.2.0.202612230117.p2.g49d4b7e.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/cluster-nfd-operator
LABEL io.openshift.build.commit.id=49d4b7eb917fa8e127064f6756e2a306492681aa
LABEL com.redhat.art.name=cluster-nfd-operator-fbc
LABEL com.redhat.art.nvr=cluster-nfd-operator-fbc-5.2.0-20261223195012
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/openshift5/ose-cluster-nfd-operator-bundle@sha256:5ad6c357fda4f23fcc71dcc79835ddb6031e1824c650f6a5b211bae6ca2968a5
LABEL com.redhat.art.private-fixes=false
