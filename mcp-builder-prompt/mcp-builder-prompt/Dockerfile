FROM kalilinux/kali-rolling

WORKDIR /app

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1

# Install system deps, Python, and pentest tools
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 python3-pip python3-venv ca-certificates \
    nmap nikto sqlmap wpscan dirb exploitdb \
    tini iputils-ping && \
    update-ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# Copy requirements and install
COPY requirements.txt .
RUN pip3 install --no-cache-dir -r requirements.txt

# Copy server code
COPY kalipentest_server.py .

# Create non-root user
RUN useradd -m -u 1000 mcpuser && chown -R mcpuser:mcpuser /app
USER mcpuser

ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["python3", "kalipentest_server.py"]


