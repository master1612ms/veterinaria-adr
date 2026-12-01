#!/bin/bash
# Servidor Veterinaria - Proyecto ADR 2026
[ "$EUID" -ne 0 ] && { echo "Ejecuta con sudo"; exit 1; }

DIR="$(cd "$(dirname "$0")" && pwd)"
for m in "$DIR"/modulos/*.sh; do source "$m"; done

while true; do
  clear
  echo "=== SERVIDOR VETERINARIA ==="
  echo "1) Usuarios y grupos"
  echo "2) Procesos"
  echo "3) Automatización de tareas"
  echo "4) Respaldos"
  echo "5) Seguridad / Monitoreo"
  echo "0) Salir"
  read -p "Opción: " op
  case $op in
    1) echo "Pendiente: modulo usuarios"; sleep 1 ;;
    2) echo "Pendiente: modulo procesos"; sleep 1 ;;
    3) echo "Pendiente: modulo automatizacion"; sleep 1 ;;
    4) echo "Pendiente: modulo respaldos"; sleep 1 ;;
    5) echo "Pendiente: modulo monitoreo"; sleep 1 ;;
    0) exit 0 ;;
    *) echo "Opción inválida"; sleep 1 ;;
  esac
done
