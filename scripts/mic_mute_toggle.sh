#!/usr/bin/env bash

wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle

icon="high"
status="Active"

if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED; then
  icon="muted"
  status="Muted"
fi

swayosd-client --custom-message "Microphone $status" --custom-icon "source-volume-$icon-symbolic"
