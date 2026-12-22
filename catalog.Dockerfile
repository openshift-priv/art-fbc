# The builder image is expected to contain
# /bin/opm (with serve subcommand)
FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.18 as builder

# Copy FBC root into image at /configs and pre-populate serve cache
ADD catalog /configs
RUN ["/bin/opm", "serve", "/configs", "--cache-dir=/tmp/cache", "--cache-only"]

FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.18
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
ENV __doozer_group=cert-manager-1.19
ENV __doozer_key=cert-manager-operator
ENV __doozer_version=1.19.0
ENV __doozer_release=20261222182137.ocp4.18
ENV __doozer_bundle_nvrs=cert-manager-operator-metadata-container-1.19.0.202612221708.p2.gaf34ff9.assembly.stream.el9-1
LABEL io.openshift.build.source-location=https://github.com/openshift/cert-manager-operator
LABEL io.openshift.build.commit.id=af34ff904764e434c95a45598076209b365fbda9
LABEL com.redhat.art.name=cert-manager-operator-fbc
LABEL com.redhat.art.nvr=cert-manager-operator-fbc-1.19.0-20261222182137.ocp4.18
LABEL com.redhat.art.bundle.pullspec=registry.redhat.io/cert-manager/cert-manager-operator-bundle@sha256:8b0bed32d373f859ad0b8f33a16fd4e33c96d098335f247b24a70280d293b177
LABEL com.redhat.art.private-fixes=false
