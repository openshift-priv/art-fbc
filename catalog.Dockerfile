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
ENV __doozer_key=pf-status-relay-operator
ENV __doozer_version=5.2.0
ENV __doozer_release=20261211005810
ENV __doozer_bundle_nvrs=pf-status-relay-operator-bundle-container-v5.2.0.202612101603.p2.gf370a8d.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/pf-status-relay-operator
LABEL io.openshift.build.commit.id=f370a8d31708873234d96c4de7ef91cef3cfc930
LABEL com.redhat.art.name=pf-status-relay-operator-fbc
LABEL com.redhat.art.nvr=pf-status-relay-operator-fbc-5.2.0-20261211005810
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/openshift5/pf-status-relay-operator-bundle@sha256:ac6eef3695ba9d1ada7b3ef9c616a5b0900e8569a045fa0837ff4e9168b38c1e
LABEL com.redhat.art.private-fixes=false
