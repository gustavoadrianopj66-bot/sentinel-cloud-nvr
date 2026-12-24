#!/bin/bash
REMOTE="drive:Cameras/Garagem"

# Carrega TELEGRAM_BOT_TOKEN e TELEGRAM_ALLOWED_USERS direto do seu .env
set -a
source $HOME/.env
set +a

# Pega o primeiro ID caso haja mais de um separado por vírgula
CHAT_ID=$(echo "$TELEGRAM_ALLOWED_USERS" | cut -d',' -f1 | tr -d ' "'\''')

# Lista arquivos que já passaram de 60 dias
ANTIGOS=$(/usr/bin/rclone lsf "$REMOTE" --recursive --files-only --min-age 60d)

# Se não houver nada com mais de 60 dias, encerra sem mandar mensagem
[ -z "$ANTIGOS" ] && exit 0

QTD=$(echo "$ANTIGOS" | wc -l)
DATAS=$(echo "$ANTIGOS" | cut -d'/' -f1 | sort -u | tr '\n' ' ')

# Apaga os arquivos com mais de 60 dias e limpa pastas vazias
/usr/bin/rclone delete "$REMOTE" --min-age 60d --drive-use-trash=false
/usr/bin/rclone rmdirs "$REMOTE" --leave-root --drive-use-trash=false

# Envia o aviso no Telegram
MENSAGEM="🧹 Limpeza Câmera Garagem: foram apagados $QTD arquivos com mais de 60 dias (datas: $DATAS)."
curl -s -X POST "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
  -d chat_id="$CHAT_ID" \
  --data-urlencode text="$MENSAGEM" > /dev/null
