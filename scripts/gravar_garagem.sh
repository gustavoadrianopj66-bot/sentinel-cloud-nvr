#!/bin/bash
export TZ="America/Sao_Paulo"
exec /usr/bin/ffmpeg \
  -rtsp_transport udp \
  -fflags +genpts \
  -i "rtsp://USUARIO:SENHA@IP_DA_CAMERA:554/onvif1" \
  -c:v copy -c:a aac -tag:v hvc1 \
  -f segment -segment_time 300 -reset_timestamps 1 -strftime 1 \
  $HOME/cameras/garagem/garagem_%Y-%m-%d_%H-%M-%S.mp4
