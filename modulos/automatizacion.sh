#       MODULO: AUTOMATIZACION DE TAREAS 
TAREA_CRON_1='mkdir -p /var/backups/veterinaria && tar -czf /var/backups/veterinaria/expedientes_$(date +\%F).tar.gz /srv/veterinaria/expedientes'
TAREA_CRON_2='echo "Recordatorio de vacunas de la semana: $(date)" >> /var/log/veterinaria_recordatorios.log'
TAREA_AT_1='ls -l /srv/veterinaria/citas > /var/log/reporte_citas.txt'
TAREA_AT_2='df -h /srv/veterinaria > /var/log/reporte_disco.txt'

campo_cron_valido() {
  local re='^(\*|[0-9]+([,-][0-9]+)*|\*/[0-9]+)$'
  [[ $1 =~ $re ]]
}

programar_cron() {
  echo "${AZUL}Tareas disponibles para cron:${NC}"
  echo "1) Respaldo de expedientes (tar gzip)"
  echo "2) Recordatorio de vacunas"
  echo "3) Otra tarea (escribe el comando)"
  read -p "¿Qué tarea quieres programar?: " t
  case $t in
    1) tarea="$TAREA_CRON_1" ;;
    2) tarea="$TAREA_CRON_2" ;;
    3) read -p "Comando a ejecutar: " tarea
       [ -z "$tarea" ] && { err "Comando vacío"; return; } ;;
    *) err "Opción inválida"; return ;;
  esac
  echo "Usa * para 'todos'. Ejemplo: minuto 30, hora 23, resto *  =  todos los días 11:30 pm"
  read -p "Minuto (0-59): " mi
  read -p "Hora (0-23): " h
  read -p "Día del mes (1-31 o *): " d
  read -p "Mes (1-12 o *): " mes
  read -p "Día de la semana (0-6, 0=domingo, o *): " ds
  for campo in "$mi" "$h" "$d" "$mes" "$ds"; do
    campo_cron_valido "$campo" || { err "Valor inválido: '$campo'"; return; }
  done
  linea="$mi $h $d $mes $ds $tarea"
  (crontab -l 2>/dev/null; echo "$linea") | crontab -
  ok "Tarea programada en cron"
  echo "$linea"
  log "Cron: $linea"
}

programar_at() {
  requiere at at || return
  systemctl is-active --quiet atd || { aviso "Iniciando atd..."; systemctl start atd; }
  echo "${AZUL}Tareas disponibles para at:${NC}"
  echo "1) Reporte de las citas (carpeta citas)"
  echo "2) Reporte de espacio en disco"
  echo "3) Otra tarea (escribe el comando)"
  read -p "¿Qué tarea quieres programar?: " t
  case $t in
    1) tarea="$TAREA_AT_1" ;;
    2) tarea="$TAREA_AT_2" ;;
    3) read -p "Comando a ejecutar: " tarea
       [ -z "$tarea" ] && { err "Comando vacío"; return; } ;;
    *) err "Opción inválida"; return ;;
  esac
  echo "Ejemplos de fecha/hora:  18:30  |  18:30 tomorrow  |  10:00 12/05/2026 (MM/DD/AAAA)  |  now + 2 minutes"
  read -p "¿Cuándo?: " cuando
  [ -z "$cuando" ] && { err "Fecha vacía"; return; }
  if echo "$tarea" | at $cuando; then
    ok "Tarea programada con at"
    log "At ($cuando): $tarea"
    atq
  else
    err "Fecha u hora inválida"
  fi
}

ver_tareas() {
  echo "${AZUL}--- Tareas de cron ---${NC}"
  crontab -l 2>/dev/null || echo "(sin tareas)"
  echo; echo "${AZUL}--- Tareas de at ---${NC}"
  atq 2>/dev/null; [ -z "$(atq 2>/dev/null)" ] && echo "(sin tareas)"
}

menu_automatizacion() {
  while true; do
    clear
    echo "${AZUL}    AUTOMATIZACIÓN DE TAREAS ${NC}"
    echo "1) Cron (tareas recurrentes)"
    echo "2) At (tarea de una sola vez)"
    echo "3) Ver tareas programadas"
    echo "0) Volver"
    read -p "Opción: " o
    case $o in
      1) programar_cron; pausa ;;
      2) programar_at; pausa ;;
      3) ver_tareas; pausa ;;
      0) return ;;
      *) err "Opción inválida"; sleep 1 ;;
    esac
  done
}
