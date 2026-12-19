#!/usr/bin/env bash
set -u

echo "== Sistema =="
uname -a

echo
echo "== Rede =="
ip -br address
ip route

echo
echo "== Ferramentas =="
command -v medusa || true
command -v sshd || true
command -v vsftpd || true

echo
echo "== Serviços locais =="
systemctl is-active ssh 2>/dev/null || true
systemctl is-active vsftpd 2>/dev/null || true
ss -tlnp 2>/dev/null | grep -E ':(21|22)\b' || true
