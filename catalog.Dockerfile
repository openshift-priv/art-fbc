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
ENV __doozer_key=pf-status-relay-operator
ENV __doozer_version=5.1.0
ENV __doozer_release=20261210085029
ENV __doozer_bundle_nvrs=pf-status-relay-operator-bundle-container-v5.1.0.202612100059.p2.ga2d3d9f.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/pf-status-relay-operator
LABEL io.openshift.build.commit.id=a2d3d9feaabd9b031b1a86dfee59adad39705ea7
LABEL com.redhat.art.name=pf-status-relay-operator-fbc
LABEL com.redhat.art.nvr=pf-status-relay-operator-fbc-5.1.0-20261210085029
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/openshift5/pf-status-relay-operator-bundle@sha256:977576cf07511f51b8766c1ee870de54b81ac5f029a54d677b24a3c0edd2e663
LABEL com.redhat.art.private-fixes=false
