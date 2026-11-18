#!/bin/bash

mode=$(ipman -s | awk -F ': ' '{print $2}' | xargs)

if [ "$mode" = "ENABLED" ]; then
  pkexec ipman -d
else
  pkexec ipman -e
fi
