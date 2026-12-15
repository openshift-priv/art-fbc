# The builder image is expected to contain
# /bin/opm (with serve subcommand)
FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.19 as builder

# Copy FBC root into image at /configs and pre-populate serve cache
ADD catalog /configs
RUN ["/bin/opm", "serve", "/configs", "--cache-dir=/tmp/cache", "--cache-only"]

FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.19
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
LABEL com.redhat.art.name=mce-fbc-unified
LABEL com.redhat.art.nvr=mce-fbc-unified-4.19-20261215141443641234.ocp4.19
ENV __doozer_group=mce-2.11
ENV __doozer_version=4.19
ENV __doozer_release=20261215141443641234.ocp4.19
ENV __doozer_bundle_nvrs=mce-backplane-operator-metadata-container-2.11.9.202612140213.p2.g806d30b.assembly.stream.el9-1,mce-backplane-operator-metadata-container-2.17.6.202612140313.p2.gdb5be86.assembly.stream.el9-1,mce-backplane-operator-metadata-container-2.8.14.202612142218.p2.gd8acabd.assembly.stream.el9-1,mce-backplane-operator-metadata-container-2.9.10.202612142113.p2.ge32a26c.assembly.stream.el9-1
