# ===== MODULO: RESPALDOS =====
pedir_rutas() {
  read -p "Carpeta a respaldar (ej. /srv/veterinaria/expedientes): " origen
  [ -d "$origen" ] || { err "La carpeta no existe"; return 1; }
  read -p "Ruta donde guardar el respaldo (ej. /mnt/e o /var/backups/veterinaria): " destino
  [ -z "$destino" ] && { err "Ruta vacía"; return 1; }
  mkdir -p "$destino" 2>/dev/null || { err "No se pudo usar $destino"; return 1; }
  fecha=$(date +%F_%H%M)
  nombre=$(basename "$origen")
}

resp_gzip() {
  pedir_rutas || return
  if tar -czf "$destino/${nombre}_$fecha.tar.gz" -C "$(dirname "$origen")" "$nombre"; then
    ok "Respaldo tar gzip creado"; ls -lh "$destino/${nombre}_$fecha.tar.gz"
    log "Respaldo tar gzip de $origen en $destino"
  else err "Falló el respaldo"; fi
}

resp_bzip2() {
  pedir_rutas || return
  if tar -cjf "$destino/${nombre}_$fecha.tar.bz2" -C "$(dirname "$origen")" "$nombre"; then
    ok "Respaldo tar bzip2 creado"; ls -lh "$destino/${nombre}_$fecha.tar.bz2"
    log "Respaldo tar bzip2 de $origen en $destino"
  else err "Falló el respaldo"; fi
}

resp_rsync() {
  requiere rsync rsync || return
  pedir_rutas || return
  if rsync -av "$origen/" "$destino/rsync_${nombre}_$fecha/"; then
    ok "Respaldo rsync creado en $destino/rsync_${nombre}_$fecha/"
    log "Respaldo rsync de $origen en $destino"
  else err "Falló rsync"; fi
}
# Dump completo de una "particion" ext4 de practica hacia la USB
resp_dump() {
  requiere dump dump || return
  echo "${AZUL}Respaldo completo con dump (nivel 0) hacia la USB${NC}"
  echo "Unidades visibles en /mnt:"; ls /mnt
  read -p "Ruta de la USB (ej. /mnt/e): " usb
  { [ -d "$usb" ] && [ -w "$usb" ]; } || { err "La ruta no existe o no se puede escribir"; return; }
  local img=/var/tmp/disco_vet.img f loopdev
  f=$(date +%F_%H%M)
  mountpoint -q /mnt/vet_origen && umount /mnt/vet_origen
  aviso "Creando partición de práctica ext4 con los datos de la veterinaria..."
  dd if=/dev/zero of="$img" bs=1M count=300 status=none || { err "No se pudo crear la imagen"; return; }
  mkfs.ext4 -q -F "$img" || { err "No se pudo formatear"; return; }
  mkdir -p /mnt/vet_origen
  mount -o loop "$img" /mnt/vet_origen || { err "No se pudo montar la imagen (loop)"; return; }
  cp -a "$RUTA_VET"/. /mnt/vet_origen/
  umount /mnt/vet_origen
  loopdev=$(losetup --find --show "$img") || { err "No se pudo preparar el loop"; return; }
  if dump -0 -f "$usb/sistema_vet_$f.dump" "$loopdev"; then
    ok "Dump completo guardado en la USB"; ls -lh "$usb/sistema_vet_$f.dump"
    log "Dump nivel 0 en $usb/sistema_vet_$f.dump"
  else err "Falló dump"; fi
  losetup -d "$loopdev"
}

restaurar_dump() {
  requiere restore restore || return
  echo "Unidades visibles en /mnt:"; ls /mnt
  read -p "Ruta del archivo .dump (ej. /mnt/e/sistema_vet_2026-12-01_1000.dump): " arch
  [ -f "$arch" ] || { err "El archivo no existe"; return; }
  local img=/var/tmp/disco_restaurado.img dest=/mnt/vet_restaurado
  mountpoint -q "$dest" && umount "$dest"
  aviso "Creando partición nueva donde restaurar..."
  dd if=/dev/zero of="$img" bs=1M count=300 status=none || { err "No se pudo crear la imagen"; return; }
  mkfs.ext4 -q -F "$img" || { err "No se pudo formatear"; return; }
  mkdir -p "$dest"
  mount -o loop "$img" "$dest" || { err "No se pudo montar la imagen (loop)"; return; }
  if (cd "$dest" && restore -rf "$arch"); then
    ok "Restauración completa en $dest"; ls -l "$dest"
    log "Restore de $arch en $dest"
  else err "Falló restore"; fi
  read -p "¿Desmontar la partición restaurada? (s/n): " r
  [ "$r" = "s" ] && umount "$dest"
}

menu_respaldos() {
  while true; do
    clear
    echo "${AZUL}=== RESPALDO DE LA INFORMACIÓN ===${NC}"
    echo "1) Tar - gzip"
    echo "2) Tar - bzip2"
    echo "3) rsync"
    echo "4) dump (respaldo completo a USB)"
    echo "5) restore (restaurar desde USB)"
    echo "0) Volver"
    read -p "Opción: " o
    case $o in
      1) resp_gzip; pausa ;;
      2) resp_bzip2; pausa ;;
      3) resp_rsync; pausa ;;
      4) resp_dump; pausa ;;
      5) restaurar_dump; pausa ;;
      0) return ;;
      *) err "Opción inválida"; sleep 1 ;;
    esac
  done
}
