FROM ubuntu:24.04
ARG PS_VERSION=7.6.11
RUN set -eux; \
    arch="$(dpkg --print-architecture)"; \
    case "$arch" in \
      amd64) hash=c57a571e6a72883d7cc17e2f9309350a5e93df5237768438b99845bf317039d6 ;; \
      arm64) hash=93145aa06ff844ec7985e801c3bd9557035a1269f1359c54311addc9f18526e2 ;; \
      *) echo "Unsupported architecture: $arch" >&2; exit 1 ;; \
    esac; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl; \
    curl --fail --location --retry 3 --proto '=https' --tlsv1.2 \
      "https://github.com/PowerShell/PowerShell/releases/download/v${PS_VERSION}/powershell-lts_${PS_VERSION}-1.deb_${arch}.deb" \
      -o /tmp/powershell.deb; \
    printf '%s  %s\n' "$hash" /tmp/powershell.deb | sha256sum -c -; \
    apt-get install -y --no-install-recommends /tmp/powershell.deb; \
    rm -f /tmp/powershell.deb; \
    rm -rf /var/lib/apt/lists/*; \
    test "$(pwsh -NoLogo -NoProfile -NonInteractive -Command '$PSVersionTable.PSVersion.ToString()')" = "$PS_VERSION"
ENV POWERSHELL_TELEMETRY_OPTOUT=1
WORKDIR /workspace
RUN pwsh -NoLogo -NoProfile -NonInteractive -Command '$ErrorActionPreference = "Stop"; Install-Module -Name PSScriptAnalyzer -RequiredVersion 1.25.0 -Scope AllUsers -Repository PSGallery -Force; Import-Module PSScriptAnalyzer -RequiredVersion 1.25.0'
