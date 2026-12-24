#!/bin/bash
DIR="$HOME/cameras/garagem"
REMOTE="drive:Cameras/Garagem"
SENSIBILIDADE="0.04"

# Evita duas execuções ao mesmo tempo
exec 200>/tmp/enviar_drive.lock
flock -n 200 || exit 0

# Analisa cada bloco fechado há mais de 1 min e marca se houve movimento
for ARQ in $(find "$DIR" -maxdepth 1 -name "garagem_*.mp4" ! -name "*_COM_MOVIMENTO.mp4" -mmin +1); do
  if /usr/bin/ffmpeg -v error -skip_frame nokey -i "$ARQ" \
     -vf "scale=160:90,select='gt(scene,${SENSIBILIDADE})',metadata=print:file=-" \
     -an -f null - 2>/dev/null | grep -q "lavfi.scene_score"; then
    mv "$ARQ" "${ARQ%.mp4}_COM_MOVIMENTO.mp4"
  fi
done

# Envia os arquivos fechados para a subpasta do dia no Drive
DATAS=$(find "$DIR" -maxdepth 1 -name "garagem_*.mp4" -mmin +1 -printf "%f\n" | cut -d'_' -f2 | sort -u)
for DATA in $DATAS; do
  /usr/bin/rclone move "$DIR" "$REMOTE/$DATA" --include "garagem_${DATA}_*.mp4" --min-age 1m --transfers 2
done

# Trava de segurança: mantém pelo menos 500 MB livres no SSD
LIVRE_MB=$(df -m / | awk 'NR==2 {print $4}')
while [ "$LIVRE_MB" -lt 500 ]; do
  ANTIGO=$(ls -t "$DIR"/garagem_*.mp4 2>/dev/null | tail -n +2 | tail -n 1)
  [ -z "$ANTIGO" ] && break
  rm -f "$ANTIGO"
  LIVRE_MB=$(df -m / | awk 'NR==2 {print $4}')
done
