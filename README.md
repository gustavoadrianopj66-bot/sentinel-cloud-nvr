# Sentinel Cloud NVR

Sistema automatizado de monitoramento CFTV 24/7 com gravação contínua em blocos de 5 minutos, detecção de movimento por análise de keyframes, organização diária automática no Google Drive e limpeza cíclica de 60 dias com notificação via Telegram.

## Componentes
- **`scripts/gravar_garagem.sh`:** captura o stream RTSP via `ffmpeg` em segmentos de 5 minutos (fuso America/Sao_Paulo), gerenciado via `systemd`.
- **`scripts/enviar_drive.sh`:** analisa blocos fechados com `ffmpeg` para adicionar `_COM_MOVIMENTO` no nome dos arquivos com atividade, move para `drive:Cameras/Garagem/AAAA-MM-DD/` via `rclone` e protege o espaço em disco.
- **`scripts/limpar_drive.sh`:** remove gravações com mais de 60 dias e pastas vazias no Google Drive, enviando relatório da limpeza via Telegram Bot API.
