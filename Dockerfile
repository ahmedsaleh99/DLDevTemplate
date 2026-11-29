FROM nvidia/cuda:12.4.1-devel-ubuntu22.04

SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ENV LANG=C.UTF-8 LC_ALL=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl bzip2 build-essential git make tini \
    && rm -rf /var/lib/apt/lists/*

ENV PATH=/root/miniforge3/bin:${PATH}
RUN mkdir -p /root/.codex
WORKDIR /app

# Install the latest Miniforge at its default location.
RUN curl -fsSL "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-$(uname -m).sh" -o /tmp/miniforge.sh \
    && bash /tmp/miniforge.sh -b \
    && rm /tmp/miniforge.sh \
    && conda init bash

COPY requirements.yaml requirements-dev.yaml ./
RUN conda env update -n base --file requirements.yaml \
    && conda env update -n base --file requirements-dev.yaml \
    && conda clean --all --yes

RUN python -c "import torch, torchvision; assert torch.version.cuda == '12.4'"

ENTRYPOINT ["tini", "--"]
CMD ["/bin/bash"]
