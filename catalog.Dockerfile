# The builder image is expected to contain
# /bin/opm (with serve subcommand)
FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.22 as builder

# Copy FBC root into image at /configs and pre-populate serve cache
ADD catalog /configs
RUN ["/bin/opm", "serve", "/configs", "--cache-dir=/tmp/cache", "--cache-only"]

FROM registry.redhat.io/openshift4/ose-operator-registry-rhel9:v4.22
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
LABEL com.redhat.art.name=quay-fbc-unified
LABEL com.redhat.art.nvr=quay-fbc-unified-4.22-20261217220632384695.ocp4.22
ENV __doozer_group=quay-3.10
ENV __doozer_version=4.22
ENV __doozer_release=20261217220632384695.ocp4.22
ENV __doozer_bundle_nvrs=container-security-operator-metadata-container-3.10.0.202612101714.p2.ga5a7731.assembly.stream.el8-1,container-security-operator-metadata-container-3.12.0.202612102023.p2.ge8b3f58.assembly.stream.el8-1,container-security-operator-metadata-container-3.14.0.202612101720.p2.gde8ecad.assembly.stream.el8-1,container-security-operator-metadata-container-3.15.0.202612101709.p2.g7514960.assembly.stream.el8-1,container-security-operator-metadata-container-3.16.0.202612162204.p2.g445d670.assembly.stream.el9-1,container-security-operator-metadata-container-3.17.0.202612162204.p2.g5db9dd8.assembly.stream.el9-1,container-security-operator-metadata-container-3.18.0.202612162204.p2.gc253104.assembly.stream.el9-1,container-security-operator-metadata-container-3.9.0.202612101715.p2.g9d0399a.assembly.stream.el8-1,container-security-operator-metadata-container-5.0.0.202612162204.p2.g38cc7ee.assembly.stream.el9-1,quay-bridge-operator-metadata-container-3.10.0.202612101714.p3.ga84de80.assembly.stream.el8-1,quay-bridge-operator-metadata-container-3.12.0.202612102023.p3.g9377bf9.assembly.stream.el8-1,quay-bridge-operator-metadata-container-3.14.0.202612102136.p3.gaa1428d.assembly.stream.el8-1,quay-bridge-operator-metadata-container-3.15.0.202612101709.p3.gf72657c.assembly.stream.el8-2,quay-bridge-operator-metadata-container-3.16.0.202612162204.p3.gf59ad11.assembly.stream.el9-1,quay-bridge-operator-metadata-container-3.17.0.202612162204.p3.g512c5cb.assembly.stream.el9-1,quay-bridge-operator-metadata-container-3.18.0.202612162204.p3.g533754f.assembly.stream.el9-1,quay-bridge-operator-metadata-container-3.9.0.202612101715.p3.g3d54d2e.assembly.stream.el8-1,quay-bridge-operator-metadata-container-5.0.0.202612162204.p3.g49c6aa9.assembly.stream.el9-1,quay-operator-metadata-container-3.10.0.202612151550.p3.g3b94150.assembly.stream.el8-1,quay-operator-metadata-container-3.12.0.202612151407.p3.g1434ae4.assembly.stream.el8-1,quay-operator-metadata-container-3.14.0.202612151550.p3.g8f14318.assembly.stream.el8-1,quay-operator-metadata-container-3.15.0.202612151550.p3.g2031825.assembly.stream.el8-1,quay-operator-metadata-container-3.16.0.202612162204.p3.g7836120.assembly.stream.el9-1,quay-operator-metadata-container-3.17.0.202612162204.p3.gd57681b.assembly.stream.el9-1,quay-operator-metadata-container-3.18.0.202612162204.p3.g3e558a8.assembly.stream.el9-1,quay-operator-metadata-container-3.9.0.202612151550.p3.g99d7990.assembly.stream.el8-1,quay-operator-metadata-container-5.0.0.202612162204.p3.g4461576.assembly.stream.el9-1
