



#    MODULO: USUARIOS Y GRUPOS
GRUPOS_VET="|veterinarios | recepcion | estetica | admin_vet |"

alta_usuario() {
  read -p "Nombre del usuario: " u
  [[ "$u" =~ ^[a-z_][a-z0-9_-]{0,31}$ ]] || { err "Nombre inválido (minúsculas, números, - y _)"; return; }
  id "$u" &>/dev/null && { err "El usuario '$u' ya existe"; return; }
  echo "Grupos de la veterinaria: $GRUPOS_VET"
  read -p "Grupo principal: " g
  getent group "$g" >/dev/null || { err "El grupo '$g' no existe"; return; }
  if useradd -m -g "$g" -s /bin/bash "$u"; then
    passwd "$u"
    ok "Usuario '$u' creado en el grupo '$g'"
    log "Alta de usuario $u (grupo $g)"
  else
    err "No se pudo crear el usuario"
  fi
}

baja_usuario() {
  read -p "Usuario a eliminar: " u
  id "$u" &>/dev/null || { err "El usuario no existe"; return; }
  [ "$(id -u "$u")" -lt 1000 ] && { err "No se pueden borrar usuarios del sistema"; return; }
  [ "$u" = "${SUDO_USER:-}" ] && { err "No puedes borrar al usuario con el que estás trabajando"; return; }
  read -p "¿Eliminar a '$u' y su carpeta personal? (s/n): " c
  [ "$c" = "s" ] || { aviso "Cancelado"; return; }
  mkdir -p "$RESPALDOS"
  tar -czf "$RESPALDOS/home_${u}_$(date +%F_%H%M).tar.gz" -C /home "$u" 2>/dev/null \
    && ok "Respaldo de su carpeta guardado en $RESPALDOS"
  if userdel -r "$u"; then
    ok "Usuario '$u' eliminado"
    log "Baja de usuario $u"
  else
    err "No se pudo eliminar el usuario"
  fi
}

consulta_usuarios() {
  read -p "Usuario a consultar (Enter = todos): " q
  if [ -n "$q" ]; then
    id "$q" &>/dev/null || { err "El usuario no existe"; return; }
    id "$q"
    getent passwd "$q" | awk -F: '{print "Home: "$6"\nShell: "$7}'
    return
  fi
  printf "%-15s %-7s %-15s %s\n" "USUARIO" "UID" "GRUPO" "HOME"
  getent passwd | awk -F: '$3>=1000 && $3<60000 {print $1}' | while read -r u; do
    printf "%-15s %-7s %-15s %s\n" "$u" "$(id -u "$u")" "$(id -gn "$u")" "$(getent passwd "$u" | cut -d: -f6)"
  done
}

alta_grupo() {
  read -p "Nombre del grupo: " g
  [[ "$g" =~ ^[a-z_][a-z0-9_-]{0,31}$ ]] || { err "Nombre inválido"; return; }
  getent group "$g" >/dev/null && { err "El grupo ya existe"; return; }
  groupadd "$g" && { ok "Grupo '$g' creado"; log "Alta de grupo $g"; }
}

baja_grupo() {
  read -p "Grupo a eliminar: " g
  getent group "$g" >/dev/null || { err "El grupo no existe"; return; }
  [ "$(getent group "$g" | cut -d: -f3)" -lt 1000 ] && { err "No se pueden borrar grupos del sistema"; return; }
  read -p "¿Eliminar el grupo '$g'? (s/n): " c
  [ "$c" = "s" ] || { aviso "Cancelado"; return; }
  if groupdel "$g"; then ok "Grupo '$g' eliminado"; log "Baja de grupo $g"
  else err "No se pudo eliminar (¿es el grupo principal de algún usuario?)"; fi
}

consulta_grupos() {
  printf "%-15s %-7s %s\n" "GRUPO" "GID" "MIEMBROS"
  getent group | awk -F: '$3>=1000 && $3<60000 {print $1":"$3":"$4}' | while IFS=: read -r g id m; do
    prim=$(awk -F: -v gid="$id" '$4==gid {printf "%s ", $1}' /etc/passwd)
    printf "%-15s %-7s %s%s\n" "$g" "$id" "$prim" "$m"
  done
}

menu_usuarios() {
  while true; do
    clear
    echo "${VERDE}    USUARIOS    ${NC}"
    echo "A) Alta de usuarios"
    echo "B) Baja de usuarios"
    echo "C) Consulta de usuarios"
    echo "0) Volver"
    read -p "Opción: " o
    case "${o,,}" in
      a) alta_usuario; pausa ;;
      b) baja_usuario; pausa ;;
      c) consulta_usuarios; pausa ;;
      0) return ;;
      *) err "Opción inválida"; sleep 1 ;;
    esac
  done
}

menu_grupos() {
  while true; do
    clear
    echo "${AZUL}   GRUPOS ${NC}"
    echo "A) Alta de grupos"
    echo "B) Baja de grupos"
    echo "C) Consulta de grupos"
    echo "0) Volver"
    read -p "Opción: " o
    case "${o,,}" in
      a) alta_grupo; pausa ;;
      b) baja_grupo; pausa ;;
      c) consulta_grupos; pausa ;;
      0) return ;;
      *) err "Opción inválida"; sleep 1 ;;
    esac
  done
}
