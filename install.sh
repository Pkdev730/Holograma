#!/data/data/com.termux/files/usr/bin/bash

GREEN='\033[0;32m'; RED='\033[0;31m'; CYAN='\033[0;36m'
YELLOW='\033[1;33m'; PURPLE='\033[0;35m'; WHITE='\033[1;37m'; NC='\033[0m'
BLACK='\033[1;30m'

# --- CONFIGURAÇÕES ---
# URL do Firebase do External (serve-proxy-ghidra)
FIREBASE_URL="https://serve-proxy-ghidra-default-rtdb.firebaseio.com"

# PACOTE DO FF MAX
FF_PACKAGE="com.dts.freefiremax" 
FF_DATA_ROOT="/storage/emulated/0/Android/data/${FF_PACKAGE}"
FF_ASSETS_DIR="${FF_DATA_ROOT}/files/contentcache/Optional/android"

# LINK DO TEU ZIP (coloca o link raw do teu assets.zip)
REMOTE_ZIP="https://raw.githubusercontent.com/Pkdev730/Holograma/main/assets.zip"
TMP_DIR="/data/data/com.termux/files/usr/tmp/ghost_cloud"

DATA_FALSA="202611211357.00"
LOGCAT_PKG="com.dp.logcatapp"

# --- CHECA DEPENDÊNCIAS ---
for cmd in adb curl unzip find; do
    if ! command -v $cmd &> /dev/null; then
        printf "\033c"
        echo -e "${RED}[!] Falta: $cmd. Rode: pkg install android-tools curl unzip${NC}"
        exit 1
    fi
done

printf "\033c"
echo -e "${BLACK}==========================================${NC}"
echo -e "${BLACK}              REAPER XITER                ${NC}"
echo -e "${BLACK}==========================================${NC}\n"

# --- CONEXÃO ADB ---
ADB_STATE=$(adb get-state 2>/dev/null | tr -d '\r\n')
if [ "$ADB_STATE" != "device" ]; then
    echo -e "${WHITE}Etapa 1: Conexão com o Dispositivo${NC}"
    echo -e "${YELLOW}ADB não conectado. Configure agora.${NC}\n"
    echo -n "IP:PORTA de PAREAMENTO: "; read -r PAIR_ADDR < /dev/tty
    echo -n "Código de 6 dígitos:    "; read -r PAIR_CODE < /dev/tty
    adb pair $PAIR_ADDR $PAIR_CODE >/dev/null 2>&1
    echo -n "IP:PORTA de CONEXÃO: "; read -r CONN_ADDR < /dev/tty
    adb connect $CONN_ADDR >/dev/null 2>&1
    if [ "$(adb get-state 2>/dev/null | tr -d '\r\n')" != "device" ]; then
        echo -e "${RED}[!] Falha na conexão.${NC}"; exit 1
    fi
fi

# --- LICENÇA ---
printf "\033c"
echo -e "${BLACK}==========================================${NC}"
echo -e "${BLACK}             VALIDAÇÃO DE LICENÇA         ${NC}"
echo -e "${BLACK}==========================================${NC}\n"
echo -n "Digite sua Key: "; read -r USER_KEY < /dev/tty

# Puxa o nó KeysUsers inteiro pra buscar a key
FIREBASE_RESPONSE=$(curl -s --max-time 5 "${FIREBASE_URL}/KeysUsers.json")

# Verifica se a key existe e tem o status "ativada"
STATUS=$(echo "$FIREBASE_RESPONSE" | grep -o "\"$USER_KEY\".*\"status\":\"ativada\"" | head -n 1)

if [ -z "$STATUS" ]; then 
    echo -e "${RED}[!] Key inválida ou expirada.${NC}"
    exit 1
fi
echo -e "${GREEN}[+] Acesso Autorizado!${NC}"
sleep 2

# --- MENU ---
declare -A ESTADO
ESTADO[1]=0

while true; do
    printf "\033c"
    echo -e "${BLACK}========================================
