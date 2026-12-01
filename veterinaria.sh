     #!/bin/bash
   SERVIDOR VETERINARIA - Proyecto ADR 2026
   Carga los módulos de la carpeta modulos/

[ "$EUID" -ne 0 ] && { echo "Ejecuta con sudo: sudo ./veterinaria.sh"; exit 1; }

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RUTA_VET="/srv/veterinaria"
RESPALDOS="/var/backups/veterinaria"
LOG="/var/log/veterinaria_admin.log"

VERDE=$'\e[32m'; ROJO=$'\e[31m'; AMARILLO=$'\e[33m'; AZUL=$'\e[36m'; NC=$'\e[0m'

log()    { echo "$(date '+%F %T') [${SUDO_USER:-root}] $1" >> "$LOG"; }
ok()     { echo "${VERDE}✔ $1${NC}"; }
err()    { echo "${ROJO}✘ $1${NC}"; }
aviso()  { echo "${AMARILLO}! $1${NC}"; }
pausa()  { echo; read -p "Presiona Enter para continuar..." _; }
requiere() { command -v "$1" >/dev/null 2>&1 || { err "Falta '$1'. Instala con: dnf install -y $2"; return 1; }; }
en_vivo() { trap ':' INT; "$@"; trap - INT; }

for m in "$DIR"/modulos/*.sh; do source "$m"; done

reporte_disco() {
  echo "${AZUL}=== ESPACIO EN DISCO DE LA VETERINARIA ===${NC}"
  du -sh "$RUTA_VET"/* 2>/dev/null
  echo; df -h "$RUTA_VET"
  log "Reporte de espacio en disco"
}

while true; do
  clear
  echo "${AZUL}   SERVIDOR VETERINARIA - ADR 2026   ${NC}"
  echo "1) Usuarios"
  echo "2) Grupos"
  echo "3) Muestre procesos"
  echo "4) Automatización de tareas"
  echo "5) Respaldo de la información"
  echo "6) Seguridad / Monitoreo"
  echo "7) Reporte de espacio en disco"
  echo "0) Salir"
  read -p "Opción: " op
  case $op in
    1) menu_usuarios ;;
    2) menu_grupos ;;
    3) menu_procesos ;;
    4) menu_automatizacion ;;
    5) menu_respaldos ;;
    6) menu_monitoreo ;;
    7) reporte_disco; pausa ;;
    0) log "Salida del script"; exit 0 ;;
    *) err "Opción inválida"; sleep 1 ;;
  esac
done
