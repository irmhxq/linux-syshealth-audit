#!/bin/bash
echo "SysHealth Script"
echo ""
echo "Uptime/CPU, RAM:"
free -h
echo ""
echo "Disk Usage:"
df -h
echo ""
echo "Failed services:"
systemctl --failed
echo ""
echo "Ports:"
ss -tulpn
