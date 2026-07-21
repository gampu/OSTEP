FROM ubuntu:24.04

# 2. Prevent interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    texlive-latex-recommended \
    python3 \
    python3-fitz \
    && rm -rf /var/lib/apt/lists/*

CMD ["/bin/bash"]