      MODULO: SEGURIDAD / MONITOREO 
interfaz() { ip route | awk '/default/ {print $5; exit}'; }

mon_nagios() {
  systemctl is-active --quiet httpd  || systemctl start httpd
  systemctl is-active --quiet nagios || systemctl start nagios
  local url="http://localhost/nagios"
  echo "Abriendo $url (usuario: nagiosadmin)"
  if [ -x /mnt/c/WINDOWS/explorer.exe ]; then /mnt/c/WINDOWS/explorer.exe "$url" 2>/dev/null
  else echo "Abre $url en tu navegador"; fi
  log "Monitoreo: Nagios"
}

mon_wireshark() {
  local IF; IF=$(interfaz); IF=${IF:-eth0}
  if command -v wireshark >/dev/null 2>&1 && [ -n "$DISPLAY$WAYLAND_DISPLAY" ]; then
    wireshark -i "$IF" -k &>/dev/null &
    echo "Wireshark abierto"
  else
    requiere tshark wireshark-cli || return
    aviso "Capturando tráfico en $IF (Ctrl+C para detener)..."
    en_vivo tshark -i "$IF"
  fi
  log "Monitoreo: Wireshark/tshark"
}

mon_nmap() {
  requiere nmap nmap || return
  local IF red obj; IF=$(interfaz); IF=${IF:-eth0}
  red=$(ip -o -4 addr show "$IF" 2>/dev/null | awk '{print $4}' | head -1)
  read -p "Objetivo (Enter = localhost; tu red: $red): " obj
  obj=${obj:-localhost}
  if [[ "$obj" == */* ]]; then nmap -sn "$obj"; else nmap -sV "$obj"; fi
  log "Monitoreo: nmap $obj"
}

mon_iftop() {
  requiere iftop iftop || return
  local IF; IF=$(interfaz); IF=${IF:-eth0}
  aviso "Tráfico en tiempo real en $IF (presiona q para salir)"
  en_vivo iftop -i "$IF"
  log "Monitoreo: iftop"
}

mon_cacti() {
  if rpm -q cacti &>/dev/null; then
    systemctl start httpd
    /mnt/c/WINDOWS/explorer.exe "http://localhost/cacti" 2>/dev/null
    log "Monitoreo: Cacti"
  else
    aviso "Cacti no está instalado (opción pendiente; requiere MariaDB, PHP y SNMP)."
  fi
}

menu_monitoreo() {
  while true; do
    clear
    echo "${AZUL}    SEGURIDAD: MONITOREO ${NC}"
    echo "a) Nagios"
    echo "b) Wireshark"
    echo "c) Nmap o iftop"
    echo "d) Cacti"
    echo "0) Volver"
    read -p "Opción: " o
    case "${o,,}" in
      a) mon_nagios; pausa ;;
      b) mon_wireshark; pausa ;;
      c) echo "1) Nmap   2) iftop"; read -p "Elige: " x
         case $x in 1) mon_nmap ;; 2) mon_iftop ;; *) err "Opción inválida" ;; esac; pausa ;;
      d) mon_cacti; pausa ;;
      0) return ;;
      *) err "Opción inválida"; sleep 1 ;;
    esac
  done
}
