FROM debian:trixie

# Packages
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \ 
        curl 

RUN install -m 0755 -d /etc/apt/keyrings
RUN curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
RUN chmod a+r /etc/apt/keyrings/docker.asc

RUN tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

RUN apt-get update &&  apt-get install -y --no-install-recommends \
        gcc \
        libc6-dev \
        wget \
        nano \
        jq \
        git \
        kitty \
        chromium \
        libssl-dev \
        pkg-config \
        build-essential \
        xvfb  mesa-utils x11-utils   scrot   xdotool   mesa-vulkan-drivers   libgl1-mesa-dri \
        docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin docker-ce-rootless-extras uidmap iproute2 slirp4netns fuse-overlayfs dbus-user-session \
        libgstreamer1.0-dev \
        libgstreamer-plugins-base1.0-dev \
        libgstreamer-plugins-bad1.0-dev \
        gstreamer1.0-plugins-base \
        gstreamer1.0-plugins-good \
        gstreamer1.0-plugins-bad \
        gstreamer1.0-plugins-ugly \
        gstreamer1.0-libav \
        gstreamer1.0-tools \
        gstreamer1.0-x \
        gstreamer1.0-alsa \
        gstreamer1.0-gl \
        gstreamer1.0-gtk3 \
        gstreamer1.0-qt5 \
        gstreamer1.0-pulseaudio \
        libheif-dev \
        libclang-dev



RUN useradd -ms /bin/bash dev
USER dev

ENV NVM_DIR=/home/dev/.nvm

RUN true && \
    curl https://sh.rustup.rs -sSf | sh -s -- -y && \
    curl -LsSf https://astral.sh/uv/install.sh | sh && \
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.41.0/install.sh | bash && \
    curl -fsSL https://get.pnpm.io | env ENV="$HOME/.bashrc" SHELL="$(which bash)" bash -

RUN ~/.cargo/bin/cargo install cargo-binstall
RUN ~/.cargo/bin/cargo-binstall just cargo-audit

RUN . $NVM_DIR/nvm.sh && nvm install 26

# Frontend code
RUN curl -fsSL https://opencode.ai/v2/install | bash


# Transfer configs
COPY --chown=dev:dev opencode.json /home/dev/.config/opencode/opencode.json
COPY --chown=dev:dev cli.json /home/dev/.config/opencode/
COPY --chown=dev:dev GLOBAL_AGENTS.md /home/dev/.config/opencode/AGENTS.md
COPY --chown=dev:dev daemon.json /home/dev/.config/docker/
COPY --chown=dev:dev .opencode/skills /home/dev/.config/opencode/skills

ENV PATH="/home/dev/.opencode/bin:$PATH"
ENV OPENCODE_DISABLE_FREE_MODELS=1

ENTRYPOINT [ "bash" ]