#!/bin/bash
echo "=================================================="
echo "SysHealth Script"
echo "Hostname: $(hostname)"
echo "Date: $(date)"
echo "=================================================="
echo "Uptime:"
uptime
echo "=================================================="
echo "RAM:"
free -h
echo "=================================================="
echo "Disk Usage:"
df -h
echo "=================================================="
echo "Failed services:"
systemctl --failed
echo "=================================================="
echo "Ports:"
ss -tulpn
