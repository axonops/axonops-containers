ARG STRIMZI_VERSION=1.4.0
ARG KAFKA_VERSION=4.3.2
ARG STRIMZI_BASE_DIGEST=required
# UBI 9 minimal: provides microdnf for bases that ship without it (Strimzi 1.4.0+)
ARG UBI9_MINIMAL_DIGEST=sha256:1bc3c5c15720506a0cf48adfdf8b623dfe704377e007d7bbae8d14876392ca6a

FROM registry.access.redhat.com/ubi9/ubi-minimal@${UBI9_MINIMAL_DIGEST} AS ubi

FROM quay.io/strimzi/kafka@${STRIMZI_BASE_DIGEST}

# Re-declare ARGs after FROM (Docker ARG scope rule - ARGs before FROM only available in FROM line)
ARG STRIMZI_VERSION
ARG KAFKA_VERSION
ARG STRIMZI_BASE_DIGEST
ARG AXON_AGENT_VERSION=2.0.36

RUN echo "AXONOPS_BUILD: Inheriting from strimzi/kafka:${STRIMZI_VERSION}-kafka-${KAFKA_VERSION} (digest: ${STRIMZI_BASE_DIGEST})"

ARG AGENT_PACKAGE=axon-agent
# Default to kafka3 agent, but can be overridden for Kafka 4.x builds with axon-kafka4-agent
ARG KAFKA_AGENT_PACKAGE=axon-kafka3-agent
ARG AXONOPS_REPO_FILE=axonops.repo.release

USER root

# Update all packages to latest versions (security patches). This includes the JDK
# up to Strimzi 1.3; from 1.4.0 the JDK is not an RPM and comes with the base image.
RUN --mount=type=bind,from=ubi,source=/,target=/mnt/ubi \
    --mount=type=bind,source=files/microdnf.sh,target=/mnt/microdnf.sh \
    bash /mnt/microdnf.sh update -y \
    && bash /mnt/microdnf.sh clean all \
    && rm -rf /var/cache/yum /var/cache/dnf

# Add AxonOps repo
COPY files/${AXONOPS_REPO_FILE} /etc/yum.repos.d/axonops-yum.repo
RUN --mount=type=bind,from=ubi,source=/,target=/mnt/ubi \
    --mount=type=bind,source=files/microdnf.sh,target=/mnt/microdnf.sh \
    bash /mnt/microdnf.sh --setopt=install_weak_deps=0 --setopt=tsflags=nodocs install -y \
        ${KAFKA_AGENT_PACKAGE} \
        ${AGENT_PACKAGE}-${AXON_AGENT_VERSION}-1 \
    && bash /mnt/microdnf.sh clean all \
    && rm -f /etc/axonops/axon-agent.yml \
    && mv /var/lib/axonops /var/lib/axonops-template \
    && mkdir -p /var/lib/kafka/data-0/axonops && ln -sf /var/lib/kafka/data-0/axonops /var/lib/axonops \
    && chown -R kafka:axonops /var/lib/kafka/data-0/axonops \
    && chown -R kafka:axonops /var/lib/axonops-template \
    && chmod 770 /var/lib/axonops-template

# load axonops components
COPY files/axonops-wrapper.sh /opt/kafka/axonops-wrapper.sh
RUN chmod 755 /opt/kafka/axonops-wrapper.sh \
 && ([ -f /opt/kafka/kafka_run.sh ] && sed -i '$i source /opt/kafka/axonops-wrapper.sh' /opt/kafka/kafka_run.sh || true) \
 && ([ -f /opt/kafka/kafka_connect_run.sh ] && sed -i '$i source /opt/kafka/axonops-wrapper.sh' /opt/kafka/kafka_connect_run.sh || true) \
 && ([ -f /opt/kafka/zookeeper_run.sh ] && sed -i '2i source /opt/kafka/axonops-wrapper.sh' /opt/kafka/zookeeper_run.sh || true)

# Add custom Kafka run script
# COPY files/kafka_run.sh.361 /opt/kafka/kafka_run.sh
# RUN chmod 755 /opt/kafka/kafka_run.sh

# # Setup permissions and group membership
RUN usermod -a -G axonops kafka \
    && touch /opt/kafka/server.log /opt/kafka/controller.log /opt/kafka/connect.log /var/run/utmp \
    && mkdir -p /var/log/kafka \
    && chown kafka:axonops /var/log/kafka \
    && chown kafka:axonops /opt/kafka/server.log /opt/kafka/controller.log \
    && chmod g+w /etc/axonops

USER kafka
