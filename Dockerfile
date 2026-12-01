# https://github.com/kmindi/openjdk-ant-docker/blob/master/Dockerfile
FROM eclipse-temurin:11-jdk-noble AS builder

ARG ANT_VERSION=1.10.18
ARG ANT_SHA512=c510d744876d8da48dabc9495b023b6ec5284a0f18b40ee50d98ce099e791ca5c73e3cd4c80d3c90d3efc03f9620be43aad0a373ed47198284f7e3373e0db2c3
ENV ANT_HOME=/opt/ant

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates wget \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /tmp
RUN wget -O "apache-ant-${ANT_VERSION}-bin.tar.gz" \
        "https://dlcdn.apache.org/ant/binaries/apache-ant-${ANT_VERSION}-bin.tar.gz" \
    && echo "${ANT_SHA512}  apache-ant-${ANT_VERSION}-bin.tar.gz" | sha512sum -c - \
    && tar -xzf "apache-ant-${ANT_VERSION}-bin.tar.gz" -C /opt/ \
    && ln -s "/opt/apache-ant-${ANT_VERSION}" /opt/ant \
    && rm "apache-ant-${ANT_VERSION}-bin.tar.gz"

ENV PATH="${ANT_HOME}/bin:${PATH}"

RUN mkdir -p /l1j/emblem /l1j/log /l1j/data/mapcache /l1j/keys \
    && chown -R 65532:65532 /l1j

COPY lib /l1j/lib
COPY build.xml /l1j
COPY src /l1j/src

WORKDIR /l1j
RUN ant -noinput

#### Runtime
FROM gcr.io/distroless/java17-debian13:nonroot

EXPOSE 2000

WORKDIR /l1j

COPY --chown=65532:65532 maps /l1j/maps
COPY --chown=65532:65532 data /l1j/data
COPY --chown=65532:65532 lib /l1j/lib
COPY --chown=65532:65532 config /l1j/config
COPY --from=builder --chown=65532:65532 /l1j/l1jen.jar /l1j/l1jen.jar
COPY --from=builder --chown=65532:65532 /l1j/emblem /l1j/emblem
COPY --from=builder --chown=65532:65532 /l1j/log /l1j/log
COPY --from=builder --chown=65532:65532 /l1j/keys /l1j/keys

ENV JDK_JAVA_OPTIONS="-Djava.util.logging.config.file=config/log.properties -Xms1024m -Xmx1024m -cp l1jen.jar:lib/*"

USER 65532:65532

ENTRYPOINT [ "java" ]

CMD [ "l1j.server.Server" ]
