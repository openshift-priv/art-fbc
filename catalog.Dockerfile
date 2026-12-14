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
ENV __doozer_key=ose-smb-csi-driver-operator
ENV __doozer_version=5.1.0
ENV __doozer_release=20261214132950
ENV __doozer_bundle_nvrs=ose-smb-csi-driver-operator-bundle-container-v5.1.0.202612051355.p2.gfdad395.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/csi-operator
LABEL io.openshift.build.commit.id=fdad39572ec9a2d25f3c9e729a6be50862d8e54c
LABEL com.redhat.art.name=ose-smb-csi-driver-operator-fbc
LABEL com.redhat.art.nvr=ose-smb-csi-driver-operator-fbc-5.1.0-20261214132950
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/openshift5/ose-smb-csi-driver-operator-bundle@sha256:e38fe914be2ee8ea87af612cf1bd377e7455096297e211c0971a7e63cc24b1e4
LABEL com.redhat.art.private-fixes=false
