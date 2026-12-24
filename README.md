# 🛡️ Sentinel Cloud NVR

![Linux](https://img.shields.io/badge/OS-Ubuntu%20Server-E95420?logo=ubuntu&logoColor=white)
![Bash](https://img.shields.io/badge/Shell-Bash-4EAA25?logo=gnu-bash&logoColor=white)
![FFmpeg](https://img.shields.io/badge/Video-FFmpeg-007808?logo=ffmpeg&logoColor=white)
![Rclone](https://img.shields.io/badge/Cloud-Rclone%20%2B%20Google%20Drive-3776AB?logo=google-drive&logoColor=white)
![Telegram](https://img.shields.io/badge/Alerts-Telegram%20Bot%20API-26A5E4?logo=telegram&logoColor=white)

Sistema **NVR (Network Video Recorder) 24/7 automatizado** para servidores Linux de baixo consumo. Captura fluxos RTSP de câmeras IP continuamente, identifica blocos com movimentação por análise leve de *keyframes*, organiza as gravações por data no Google Drive e executa limpeza cíclica com notificações via Telegram — sem depender de aplicativos pagos ou com anúncios.

---

## ✨ Funcionalidades

- **Gravação Contínua 24/7:** captura o stream RTSP via `FFmpeg` sem reencodar o vídeo (`-c:v copy`), gerando blocos de 5 minutos com horário local (`America/Sao_Paulo`).
- **Detecção de Movimento Leve:** analisa apenas *keyframes* (`-skip_frame nokey`) com filtro de mudança de cena (`gt(scene,0.04)`), renomeando automaticamente os arquivos com atividade para `*_COM_MOVIMENTO.mp4`.
- **Organização Automática em Nuvem:** move os arquivos fechados para subpastas diárias (`Cameras/Garagem/AAAA-MM-DD/`) no Google Drive via `rclone`.
- **Proteção de Disco Local:** monitora o espaço livre do SSD e remove os blocos locais mais antigos caso o armazenamento caia abaixo de 500 MB.
- **Limpeza Cíclica (60 dias) + Telegram:** apaga gravações com mais de 60 dias e diretórios vazios no Drive, enviando um resumo da operação diretamente para um bot do Telegram.

---

## 📁 Estrutura do Projeto

```text
sentinel-cloud-nvr/
├── scripts/
│   ├── gravar_garagem.sh   # Captura contínua RTSP em segmentos de 5 min (systemd)
│   ├── enviar_drive.sh     # Detecção de movimento, upload por data e proteção de disco (cron)
│   └── limpar_drive.sh     # Retenção de 60 dias no Drive e relatório via Telegram (cron)
├── .gitignore
└── README.md
```

---

## ⚙️ Pré-requisitos

- Servidor Linux (testado em Ubuntu Server)
- `ffmpeg`, `rclone` e `curl` instalados
- Remote do Google Drive configurado no `rclone` (ex: `drive:`)
- Bot do Telegram criado via `@BotFather` (opcional, para alertas de limpeza)

---

## 🚀 Passo a Passo de Instalação

1. **Clonar o repositório e dar permissão de execução:**
   ```bash
   git clone [https://github.com/gustavoadrianopj66-bot/sentinel-cloud-nvr.git](https://github.com/gustavoadrianopj66-bot/sentinel-cloud-nvr.git)
   cd sentinel-cloud-nvr
   chmod +x scripts/*.sh
   ```

2. **Configurar a câmera e o Telegram (credenciais locais, não versionadas):**
   - Em `scripts/gravar_garagem.sh`, substitua `rtsp://USUARIO:SENHA@IP_DA_CAMERA:554/onvif1` pela URL RTSP real da sua câmera.
   - Crie o arquivo `~/.env` com as variáveis do Telegram:
     ```env
     TELEGRAM_BOT_TOKEN="seu_token_aqui"
     TELEGRAM_ALLOWED_USERS="seu_chat_id_aqui"
     ```

3. **Configurar o `cron` (`crontab -e`) para envio e limpeza automáticos:**
   ```cron
   */2 * * * * /caminho/para/scripts/enviar_drive.sh
   0 3 * * * /caminho/para/scripts/limpar_drive.sh
   ```

---

## 🔧 Ajuste de Sensibilidade

No arquivo `scripts/enviar_drive.sh`, ajuste a variável `SENSIBILIDADE="0.04"`:
- **Mais falsos positivos** (chuva, insetos, variação de luz): aumente para `0.06` ou `0.08`.
- **Pouca sensibilidade** (movimentos distantes não marcados): reduza para `0.02` ou `0.03`.

---

## 📱 Visualização no Celular

Para assistir às gravações direto do Google Drive sem anúncios, conecte sua conta em um gerenciador com suporte a nuvem e player integrado (como **Cx File Explorer** no Android) e navegue por `Cameras/Garagem/AAAA-MM-DD/`.
