FROM kalilinux/kali-rolling

WORKDIR /app

ENV PYTHONUNBUFFERED=1
ENV DEBIAN_FRONTEND=noninteractive

# Set to "true" to also install metasploit-framework (adds ~2GB / long build time)
ARG INSTALL_MSF=false

# Update and install all pentest tools
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    nmap \
    masscan \
    arp-scan \
    sqlmap \
    nikto \
    wpscan \
    dirb \
    dirsearch \
    gobuster \
    feroxbuster \
    ffuf \
    nuclei \
    httpx-toolkit \
    dnsx \
    subfinder \
    amass \
    theharvester \
    exploitdb \
    hydra \
    ncrack \
    medusa \
    curl \
    wget \
    netcat-traditional \
    whois \
    dnsutils \
    enum4linux \
    enum4linux-ng \
    smbclient \
    smbmap \
    nfs-common \
    snmp \
    ldap-utils \
    redis-tools \
    default-mysql-client \
    ftp \
    telnet \
    tftp-hpa \
    traceroute \
    whatweb \
    wafw00f \
    wordlists \
    sslscan \
    testssl.sh \
    arjun \
    commix \
    hashcat \
    john \
    evil-winrm \
    impacket-scripts \
    python3-impacket \
    responder \
    proxychains4 \
    socat \
    net-tools \
    iputils-ping \
    git \
    jq \
    p7zip-full \
    --no-install-recommends && \
    if [ "$INSTALL_MSF" = "true" ]; then apt-get install -y --no-install-recommends metasploit-framework; fi && \
    gzip -dkf /usr/share/wordlists/rockyou.txt.gz 2>/dev/null || true && \
    ( rm -f /usr/share/libpostal 2>/dev/null; mkdir -p /usr/share/libpostal; touch /usr/share/libpostal/transliteration ) && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Create venv to avoid conflicts with Debian-managed system packages
RUN python3 -m venv /app/venv
ENV PATH="/app/venv/bin:$PATH"

# Install Python deps inside venv (no system conflict)
COPY requirements.txt .
RUN /app/venv/bin/pip install --no-cache-dir -r requirements.txt

# Copy server
COPY pentest_server.py .

# Create non-root user with sudo for raw-socket network tools
RUN useradd -m -u 1000 mcpuser && \
    chown -R mcpuser:mcpuser /app && \
    echo "mcpuser ALL=(ALL) NOPASSWD: /usr/bin/nmap, /usr/bin/masscan, /usr/sbin/arp-scan" >> /etc/sudoers

USER mcpuser

CMD ["/app/venv/bin/python3", "pentest_server.py"]
