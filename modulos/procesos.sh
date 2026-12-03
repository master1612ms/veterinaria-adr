#       MODULO: PROCESOS 
procesos_usuario() {
  echo "${AZUL}Usuarios con procesos activos:${NC}"
  ps -eo user:20= | sort -u | tr '\n' ' '; echo; echo
  read -p "Usuario: " u
  id "$u" &>/dev/null || { err "El usuario no existe"; return; }
  ps -u "$u" -o pid,user:12,%cpu,%mem,etime,comm
  echo; echo "Total: $(ps -u "$u" --no-headers | wc -l) procesos"
  log "Consulta de procesos del usuario $u"
}

procesos_sistema() {
  echo "${AZUL}Top 20 procesos por uso de CPU:${NC}"
  ps -eo pid,user:12,%cpu,%mem,comm --sort=-%cpu | head -21
  echo; echo "${AZUL}Servicios clave del servidor:${NC}"
  for s in crond atd httpd nagios; do
    printf "%-8s %s\n" "$s" "$(systemctl is-active $s 2>/dev/null)"
  done
  log "Consulta de procesos del sistema"
}

menu_procesos() {
  while true; do
    clear
    echo "${AZUL}    PROCESOS    ${NC}"
    echo "A) Por usuario activo"
    echo "B) Del sistema"
    echo "0) Volver"
    read -p "Opción: " o
    case "${o,,}" in
      a) procesos_usuario; pausa ;;
      b) procesos_sistema; pausa ;;
      0) return ;;
      *) err "Opción inválida"; sleep 1 ;;
    esac
  done
}
