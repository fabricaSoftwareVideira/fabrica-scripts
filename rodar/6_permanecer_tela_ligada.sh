#!/bin/bash

echo "Configurando o sistema para manter a tela sempre ligada..."

# 1. Desativa o tempo de espera da tela (nunca desligar)
gsettings set org.gnome.desktop.session idle-delay 0

# 2. Desativa o bloqueio automático de tela
gsettings set org.gnome.desktop.screensaver lock-enabled false

# 3. Impede que a tela bloqueie ao suspender (opcional)
gsettings set org.gnome.desktop.screensaver ubuntu-lock-on-suspend false

# 4. Configura para não suspender quando estiver na energia (AC)
gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type 'nothing'

echo "Configurações aplicadas com sucesso!"
echo "A tela não irá mais desligar ou solicitar senha por inatividade."