
ARG VERSION=10314
FROM seanly/toolset:nodejs-v22-1 AS build

COPY . /code
WORKDIR /code

RUN <<EOF
npm install
apt update && apt install make automake -y
make
EOF

FROM seanly/toolset:ubuntu-22.04-1 AS package

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y \
    build-essential \
    devscripts \
    debhelper \
    fakeroot \
    git \
    sudo \
    curl \
    wget \
    python3 \
    dpkg-dev && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /code
COPY --from=build /code/ /code/

# 验证dpkg-buildpackage是否可用，然后执行构建
RUN <<EOF
set -e
which dpkg-buildpackage || (echo "dpkg-buildpackage not found" && exit 1)
dpkg-buildpackage -A -rfakeroot -us -uc -tc
EOF

FROM seanly/scratch AS local

COPY --from=package /jitsi-meet-web_*.deb /dist/

FROM jitsi/web:stable-${VERSION} AS web

COPY --from=package /jitsi-meet-web_*.deb /tmp/dist/

RUN <<EOF
for deb_file in /tmp/dist/*.deb; do
    if [ -f "$deb_file" ]; then
        dpkg -i "$deb_file"
    fi
done
rm -rf /tmp/dist

mv /usr/share/jitsi-meet/interface_config.js /defaults
EOF

FROM docker.opsbox.dev/jitsi/jicofo:stable-${VERSION} AS jicofo
FROM docker.opsbox.dev/jitsi/jvb:stable-${VERSION} AS jvb
FROM docker.opsbox.dev/jitsi/prosody:stable-${VERSION} AS prosody