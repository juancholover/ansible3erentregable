#!/bin/bash
# COMANDO ULTRA-CORTO para ejecutar en Ubuntu
# Copiá y pegá estas 3 líneas en la terminal de Ubuntu:

sudo apt update && sudo apt install -y ansible
cd ~ && curl -o config.sh https://pastebin.com/raw/XXXXX || wget https://pastebin.com/raw/XXXXX -O config.sh
bash config.sh
