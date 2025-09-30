# Use Kali Linux as base image for security tools
FROM kalilinux/kali-rolling:latest

# Set working directory
WORKDIR /app

# Set environment variables
ENV PYTHONUNBUFFERED=1
ENV DEBIAN_FRONTEND=noninteractive

# Update package lists and install dependencies
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    nmap \
    nikto \
    sqlmap \
    wpscan \
    dirb \
    exploitdb \
    gobuster \
    whatweb \
    curl \
    wget \
    dnsutils \
    whois \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Create virtual environment
RUN python3 -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Copy requirements first for better caching
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy the server code
COPY kali_security_server.py .

# Create non-root user with necessary capabilities
RUN useradd -m -u 1000 mcpuser && \
    chown -R mcpuser:mcpuser /app && \
    chown -R mcpuser:mcpuser /opt/venv

# Set capabilities for network tools (allows non-root to use raw sockets)
RUN setcap cap_net_raw,cap_net_admin+eip /usr/bin/nmap || true

# Switch to non-root user
USER mcpuser

# Run the server
CMD ["python", "kali_security_server.py"]