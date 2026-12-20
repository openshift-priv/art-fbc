# The builder image is expected to contain
# /bin/opm (with serve subcommand)
FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.17 as builder

# Copy FBC root into image at /configs and pre-populate serve cache
ADD catalog /configs
RUN ["/bin/opm", "serve", "/configs", "--cache-dir=/tmp/cache", "--cache-only"]

FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.17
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
ENV __doozer_group=osus-5.0
ENV __doozer_key=openshift-update-service-rhel9-operator
ENV __doozer_version=5.0.0
ENV __doozer_release=20261220030730.ocp4.17
ENV __doozer_bundle_nvrs=openshift-update-service-rhel9-operator-metadata-container-5.0.0.202612151907.p2.g1b1b6b0.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/cincinnati-operator
LABEL io.openshift.build.commit.id=1b1b6b01b76dc3c04b597f5994732e3fbac963c3
LABEL com.redhat.art.name=openshift-update-service-rhel9-operator-fbc
LABEL com.redhat.art.nvr=openshift-update-service-rhel9-operator-fbc-5.0.0-20261220030730.ocp4.17
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/openshift-update-service/cincinnati-operator-bundle@sha256:e86aec94ec8a9c67a569d4c9d3bf20d65f6c33b716b3af013a7ae88d730083f8
LABEL com.redhat.art.private-fixes=false
