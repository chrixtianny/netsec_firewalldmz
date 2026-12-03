FROM kathara/base

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    squid squid-langpack nginx dnsmasq curl tcpdump bind9-dnsutils \
 && rm -rf /var/lib/apt/lists/*