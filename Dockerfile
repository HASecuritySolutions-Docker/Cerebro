# Cerebro 0.9.4 predates the Guice fix needed for Java 16+ (lmenezes/cerebro#514),
# so stay on a maintained Java 11 runtime.
FROM eclipse-temurin:11-jre-noble

LABEL maintainer="Justin Henderson justin@hasecuritysolutions.com"
LABEL version="0.9.4-rel2"

ARG CEREBRO_VERSION=0.9.4
ARG CEREBRO_SHA256=49857aa39b1149b3524b7f9a2227c8c9239dbfe606c022b1c903111ee1bd92ea

# curl stays in the image for the healthcheck (curl http://localhost:9000).
# The base image's "ubuntu" user (uid 1000) is replaced so cerebro keeps
# uid/gid 1000, as in earlier images.
RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends curl unzip \
    && curl -fsSL https://github.com/lmenezes/cerebro/releases/download/v${CEREBRO_VERSION}/cerebro-${CEREBRO_VERSION}.zip -o /opt/cerebro.zip \
    && echo "${CEREBRO_SHA256}  /opt/cerebro.zip" | sha256sum -c - \
    && cd /opt \
    && unzip -q cerebro.zip \
    && rm cerebro.zip \
    && mv -f /opt/cerebro-${CEREBRO_VERSION} /opt/cerebro \
    && rm /opt/cerebro/conf/application.conf \
    && mkdir /opt/cerebro/logs \
    && touch /opt/cerebro/logs/application.log \
    && apt-get purge -y --auto-remove unzip \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*
RUN userdel -r ubuntu 2>/dev/null || true \
    && groupadd -g 1000 cerebro \
    && useradd -m -u 1000 -g cerebro -s /bin/bash cerebro \
    && chown -R cerebro:cerebro /opt/cerebro
COPY ./application.conf /opt/cerebro/conf
# Run from the install dir so the config's relative paths (./logs,
# data.path ./cerebro.db) resolve inside /opt/cerebro, which cerebro owns.
WORKDIR /opt/cerebro
USER cerebro
STOPSIGNAL SIGTERM

CMD ["/opt/cerebro/bin/cerebro"]
