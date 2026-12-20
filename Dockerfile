FROM debian:trixie

# Packages
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \ 
        gcc \
        libc6-dev \
        wget \
        nano \
        jq \
        curl \
        git \
        kitty \
        chromium \
        libssl-dev \
        pkg-config \
    && rm -rf /var/lib/apt/lists/*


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

ENV PATH="/home/dev/.opencode/bin:$PATH"
ENV OPENCODE_DISABLE_FREE_MODELS=1

ENTRYPOINT [ "bash" ]