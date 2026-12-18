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
LABEL com.redhat.art.name=acm-fbc-unified
LABEL com.redhat.art.nvr=acm-fbc-unified-4.19-20261218181506771433.ocp4.19
ENV __doozer_group=acm-2.13
ENV __doozer_version=4.19
ENV __doozer_release=20261218181506771433.ocp4.19
ENV __doozer_bundle_nvrs=acm-multiclusterhub-operator-metadata-container-2.13.16.202612180020.p2.gc576e80.assembly.stream.el9-1,acm-multiclusterhub-operator-metadata-container-2.14.8.202612180015.p2.g43812ae.assembly.stream.el9-1,acm-multiclusterhub-operator-metadata-container-2.15.0.202612180014.p2.g9269bd9.assembly.stream.el9-1,acm-multiclusterhub-operator-metadata-container-2.16.8.202612172257.p2.g1fe8e38.assembly.stream.el9-1,acm-multiclusterhub-operator-metadata-container-2.17.6.202612180016.p2.gef7698e.assembly.stream.el9-1
