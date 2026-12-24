<p align="center">
  <img src="assets/banner.png" alt="Sentinel Cloud NVR Banner" width="100%" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/OS-Ubuntu%20Server-E95420?logo=ubuntu&logoColor=white" alt="Ubuntu Server" />
  <img src="https://img.shields.io/badge/Shell-Bash-4EAA25?logo=gnu-bash&logoColor=white" alt="Bash" />
  <img src="https://img.shields.io/badge/Video-FFmpeg-007808?logo=ffmpeg&logoColor=white" alt="FFmpeg" />
  <img src="https://img.shields.io/badge/Cloud-Rclone%20%2B%20Google%20Drive-3776AB?logo=google-drive&logoColor=white" alt="Rclone" />
  <img src="https://img.shields.io/badge/Alerts-Telegram%20Bot%20API-26A5E4?logo=telegram&logoColor=white" alt="Telegram" />
  <img src="https://img.shields.io/badge/License-MIT-yellow.svg" alt="License MIT" />
</p>

Sistema **NVR (Network Video Recorder) 24/7 automatizado** para servidores Linux de baixo consumo. Captura fluxos RTSP continuamente, identifica blocos com movimentação via análise leve de *keyframes*, organiza as gravações por data no Google Drive e executa limpeza cíclica de 60 dias com notificações no Telegram.

---

## 🎯 Problema & Solução

- **Problema:** Câmeras IP econômicas exigem assinaturas mensais para nuvem ou apps cheios de anúncios, sem retenção confiável caso o cartão SD falhe.
- **Solução:** Pipeline 100% automatizado em Linux (`systemd` + `cron` + `FFmpeg` + `rclone`) que grava sem reencodar vídeo (baixo uso de CPU), marca arquivos com movimento e gerencia o ciclo de vida na nuvem com proteção contra lotação do disco local.

---

## 🏗️ Arquitetura do Fluxo

```mermaid
flowchart LR
    A[Câmera IP / RTSP] -->|Stream 24/7| B[FFmpeg + systemd<br/>Blocos de 5 min]
    B --> C[Buffer Local SSD<br/>Trava mín. 500 MB]
    C -->|Cron 2 min| D[Análise de Keyframes<br/>Marca _COM_MOVIMENTO]
    D -->|rclone move| E[(Google Drive<br/>AAAA-MM-DD/)]
    E -->|Cron 03:00| F[Limpeza Cíclica<br/>Retenção 60 dias]
    F -->|Bot API| G[Alerta Telegram]
```

---

## ✨ Funcionalidades

- **Gravação Contínua 24/7:** captura RTSP via `FFmpeg` (`-c:v copy`) em blocos de 5 minutos com horário local (`America/Sao_Paulo`).
- **Detecção de Movimento Leve:** analisa apenas *keyframes* (`-skip_frame nokey`) com filtro `gt(scene,0.04)`, renomeando arquivos com atividade para `*_COM_MOVIMENTO.mp4`.
- **Organização em Nuvem:** move os arquivos fechados para `Cameras/Garagem/AAAA-MM-DD/` no Google Drive via `rclone`.
- **Proteção de Disco Local:** remove os blocos locais mais antigos caso o espaço livre do SSD caia abaixo de 500 MB.
- **Limpeza Cíclica (60 dias) + Telegram:** apaga gravações com mais de 60 dias e envia resumo via bot do Telegram.

---

## 🔒 Segurança & Boas Práticas

- **Zero credenciais no código:** URLs RTSP, tokens e Chat IDs ficam isolados em `~/.env` (bloqueado pelo `.gitignore`).
- **Prevenção de concorrência:** uso de `flock` no upload para evitar execuções simultâneas via `cron`.
- **Resiliência:** serviço gerenciado pelo `systemd` com `Restart=always`.

---

## 📁 Estrutura do Projeto

```text
sentinel-cloud-nvr/
├── assets/banner.png           # Capa do repositório
├── examples/cam-garagem.service # Modelo systemd para gravação 24/7
├── scripts/
│   ├── gravar_garagem.sh       # Captura contínua RTSP (5 min)
│   ├── enviar_drive.sh         # Movimento, upload e trava de disco
│   └── limpar_drive.sh         # Retenção 60 dias e alerta Telegram
├── .env.example
├── .gitignore
├── LICENSE
└── README.md
```

---

## 🚀 Instalação Rápida

1. **Clonar e dar permissão:**
   ```bash
   git clone [https://github.com/gustavoadrianopj66-bot/sentinel-cloud-nvr.git](https://github.com/gustavoadrianopj66-bot/sentinel-cloud-nvr.git)
   cd sentinel-cloud-nvr && chmod +x scripts/*.sh
   ```
2. **Configurar credenciais locais:**
   - Copie `.env.example` para `~/.env` e preencha `TELEGRAM_BOT_TOKEN` e `TELEGRAM_ALLOWED_USERS`.
   - Em `scripts/gravar_garagem.sh`, substitua `rtsp://USUARIO:SENHA@IP_DA_CAMERA:554/onvif1` pela URL real.
3. **Ativar gravação (`systemd`):** ajuste `examples/cam-garagem.service`, copie para `/etc/systemd/system/` e rode `sudo systemctl enable --now cam-garagem.service`.
4. **Agendar no `cron` (`crontab -e`):**
   ```cron
   */2 * * * * /caminho/para/sentinel-cloud-nvr/scripts/enviar_drive.sh
   0 3 * * * /caminho/para/sentinel-cloud-nvr/scripts/limpar_drive.sh
   ```
