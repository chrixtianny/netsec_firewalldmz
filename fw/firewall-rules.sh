#!/bin/bash
# firewall-rules.sh - Politica de perimetro (Task 2: proxy + reverse proxy)

interface_internet="eth0"
interface_rede_interna="eth1"
interface_zona_desmilitarizada="eth2"
interface_gerenciamento="eth3"

endereco_proxy_squid="10.0.1.20"
endereco_proxy_reverso="10.0.2.10"
endereco_servidor_dns="10.0.2.11"

# Limpa regras antigas
iptables -F
iptables -X

# Default Deny: bloqueia tudo que nao for explicitamente permitido
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT

# Trafego destinado ao proprio firewall
iptables -A INPUT -i lo -j ACCEPT
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -i "$interface_gerenciamento" -j ACCEPT

# Respostas de conexoes ja permitidas (filtragem stateful)
iptables -A FORWARD -m state --state ESTABLISHED,RELATED -j ACCEPT

# Rede interna -> Internet: SOMENTE o proxy sai (portas 80 e 443)
iptables -A FORWARD -i "$interface_rede_interna" -o "$interface_internet" \
  -s "$endereco_proxy_squid" -p tcp -m multiport --dports 80,443 \
  -m state --state NEW -j ACCEPT

# Rede interna -> DNS da DMZ (UDP e TCP, porta 53)
iptables -A FORWARD -i "$interface_rede_interna" -o "$interface_zona_desmilitarizada" \
  -d "$endereco_servidor_dns" -p udp --dport 53 -m state --state NEW -j ACCEPT
iptables -A FORWARD -i "$interface_rede_interna" -o "$interface_zona_desmilitarizada" \
  -d "$endereco_servidor_dns" -p tcp --dport 53 -m state --state NEW -j ACCEPT

# Rede interna -> proxy reverso (site publico da empresa)
iptables -A FORWARD -i "$interface_rede_interna" -o "$interface_zona_desmilitarizada" \
  -d "$endereco_proxy_reverso" -p tcp -m multiport --dports 80,443 \
  -m state --state NEW -j ACCEPT

# Internet -> proxy reverso (unico servico publico da DMZ)
iptables -A FORWARD -i "$interface_internet" -o "$interface_zona_desmilitarizada" \
  -d "$endereco_proxy_reverso" -p tcp -m multiport --dports 80,443 \
  -m state --state NEW -j ACCEPT

# Gerenciamento -> dispositivos (administracao)
iptables -A FORWARD -i "$interface_gerenciamento" -m state --state NEW -j ACCEPT

# Nao existe regra para: Internet -> web, Internet -> LAN, DMZ -> LAN,
# LAN -> web, LAN -> Internet direto. Todos caem no DROP padrao.

echo "Politica de perimetro aplicada."