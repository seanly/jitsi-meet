FROM seanly/toolset:nodejs-v22-1 AS build

COPY . /code
WORKDIR /code

RUN <<EOF

npm install

apt install make automake -y

make

EOF

FROM seanly/toolset:ubuntu-22.04-1 AS package

# 避免交互式安装时的提示
ENV DEBIAN_FRONTEND=noninteractive

# 更新包列表并安装基本工具和 fakeroot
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
    nodejs \
    npm && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# 设置工作目录
WORKDIR /code
COPY --from=build /code/ /code/

RUN <<EOF
dpkg-buildpackage -A -rfakeroot -us -uc -tc
EOF

FROM seanly/scratch

COPY --from=package /jitsi-meet-web_*.deb /dist/