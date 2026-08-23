FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

# Install core dependencies for headless Chromium, plus Python and utilities
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    wget \
    gnupg \
    unzip \
    fonts-liberation \
    fonts-noto-color-emoji \
    locales \
    # Headless Chromium dependencies
    libasound2 \
    libatk-bridge2.0-0 \
    libatk1.0-0 \
    libcairo2 \
    libcups2 \
    libdbus-1-3 \
    libexpat1 \
    libfontconfig1 \
    libgbm1 \
    libglib2.0-0 \
    libgtk-3-0 \
    libnspr4 \
    libnss3 \
    libpango-1.0-0 \
    libpangocairo-1.0-0 \
    libx11-6 \
    libx11-xcb1 \
    libxcb1 \
    libxcomposite1 \
    libxcursor1 \
    libxdamage1 \
    libxext6 \
    libxfixes3 \
    libxi6 \
    libxrandr2 \
    libxrender1 \
    libxss1 \
    libxtst6 \
    lsb-release \
    xdg-utils \
    # Python
    python3 \
    python3-venv \
    && locale-gen en_US.UTF-8 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /var/cache/apt/* /tmp/*

# Install uv
RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && cp /root/.local/bin/uv /usr/local/bin/uv \
    && cp /root/.local/bin/uvx /usr/local/bin/uvx \
    && chmod +x /usr/local/bin/uv /usr/local/bin/uvx \
    && rm -rf /root/.local /root/.cache

# Create unprivileged user
RUN useradd -m -s /bin/bash gloria

# Prepare working directories
RUN mkdir -p /data/chromium/profile /data/downloads /data/gloria/logs \
    && chown -R gloria:gloria /data

# ── Install Chrome for Testing (Multi-Arch: amd64 and arm64) ──
RUN ARCH=$(dpkg --print-architecture) \
    && if [ "$ARCH" = "arm64" ]; then CFT_ARCH="linux-arm64"; else CFT_ARCH="linux64"; fi \
    && wget -q -O /tmp/chrome.zip "https://storage.googleapis.com/chrome-for-testing-public/153.0.8010.5/${CFT_ARCH}/chrome-${CFT_ARCH}.zip" \
    && unzip -q /tmp/chrome.zip -d /opt/ \
    && rm -f /tmp/chrome.zip \
    && ln -sfn /opt/chrome-${CFT_ARCH}/chrome /usr/bin/chromium \
    && ln -sfn /opt/chrome-${CFT_ARCH}/chrome /usr/bin/chromium-browser \
    && ln -sfn /opt/chrome-${CFT_ARCH}/chrome /usr/bin/google-chrome \
    && ln -sfn /opt/chrome-${CFT_ARCH}/chrome /usr/bin/google-chrome-stable \
    && chmod +x /opt/chrome-${CFT_ARCH}/chrome

# ── Install uBlock Origin Lite (Preinstalled MV3 Ad-Blocker) ────────────────
RUN mkdir -p /opt/extensions/ublock-origin-lite \
    && wget -q -O /tmp/ubolite.zip https://github.com/uBlockOrigin/uBOL-home/releases/download/2026.820.1159/uBOLite_2026.820.1159.chromium.zip \
    && unzip -q /tmp/ubolite.zip -d /opt/extensions/ublock-origin-lite/ \
    && rm -f /tmp/ubolite.zip \
    && python3 -c "import json; p='/opt/extensions/ublock-origin-lite/manifest.json'; d=json.load(open(p)); d['key']='MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAqJE6DLdtfHXfeaGDSKdUuCvvb3pYEpH7jsuYMdExgIqmKRux2dknlJAnYkamBMcirGBfwCFjqE++TAkCs8AcrYLOGRRMt8oa7DXuFWzgtQpkwigI1+dnIuYLzERLQx/O02/p//fHdDQfxWKvySnN+VHdINOHsUD6OcoC5I7CXIBSrateRpRGpFxxR6F4nWvK3aq2j3L6A/qRg+pr0QVqL8p1TOJG+vSh234YHnsO9Dsys+VNbT0k0n8enCm/VsOCMjihgHpmftd1bSfSr8s1IwBuFdaLVQKghyDn1PvhFNBkuAXu+J/z0/o5Nio+/bIz406ECI9Qtkr9kqVboFDtzwIDAQAB'; json.dump(d, open(p, 'w'), indent=2)" \
    && python3 -c "p='/opt/extensions/ublock-origin-lite/js/mode-manager.js'; s=open(p).read().replace(\"optimal: [ 'all-urls' ]\", \"optimal: [],\n    basic: [ 'all-urls' ]\"); open(p, 'w').write(s)" \
    && chmod -R 755 /opt/extensions/ublock-origin-lite \
    && chown -R gloria:gloria /opt/extensions

USER gloria
ENV HOME=/home/gloria
ENV PATH="/home/gloria/.local/bin:${PATH}"

# ── Install Chrome Bridge ───────────────────────────────────────────────────
RUN uv tool install "antigravity-chrome-bridge>=2.1.0" \
    && uv cache clean \
    && rm -rf /home/gloria/.cache

USER root

# Setup Entrypoint
COPY --chown=gloria:gloria entrypoint.sh /opt/gloria/entrypoint.sh
RUN chmod +x /opt/gloria/entrypoint.sh

# Expose MCP port
EXPOSE 8787

# Healthcheck to verify Chromium is running
HEALTHCHECK --interval=30s --timeout=10s --start-period=15s --retries=3 \
    CMD curl -s http://localhost:9222/json/version > /dev/null || exit 1

# Back to unprivileged user for runtime
USER gloria
WORKDIR /home/gloria

ENTRYPOINT ["/opt/gloria/entrypoint.sh"]
