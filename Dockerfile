# syntax=docker/dockerfile:1
FROM nvidia/cuda:12.4.1-devel-ubuntu22.04

SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ENV LANG=C.UTF-8 LC_ALL=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash-completion ca-certificates curl bzip2 build-essential git make openssh-client tini \
    && rm -rf /var/lib/apt/lists/*

ENV PATH=/root/miniforge3/bin:${PATH}
RUN mkdir -p /root/.codex
WORKDIR /app

# The dev container bind-mounts these repositories from the host.
RUN git config --system --add safe.directory /app \
    && git config --system --add safe.directory /app/third_party/pytorch-examples

# Install the latest Miniforge at its default location.
RUN curl -fsSL "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-$(uname -m).sh" -o /tmp/miniforge.sh \
    && bash /tmp/miniforge.sh -b \
    && rm /tmp/miniforge.sh \
    && conda init bash

# Conda provides Python; pip installs project dependencies.
RUN conda install --yes --name base python=3.10 pip \
    && conda clean --all --yes

COPY requirements.txt ./
RUN --mount=type=cache,target=/root/.cache/pip \
    python -m pip install -r requirements.txt

COPY requirements-dev.txt ./
RUN --mount=type=cache,target=/root/.cache/pip \
    python -m pip install -r requirements-dev.txt

RUN python -c "import torch, torchvision; assert torch.version.cuda == '12.4'"

COPY .devcontainer/bashrc /etc/dldevtemplate-bashrc
RUN printf '\nsource /etc/dldevtemplate-bashrc\n' >> /root/.bashrc

ENTRYPOINT ["tini", "--"]
CMD ["/bin/bash"]
