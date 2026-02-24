#!/bin/bash

clear
echo "======================================"
echo "      ANDROID INTEGRITY CHECKER"
echo "======================================"
echo ""

read -p "Digite o IP:PORTA (ex: 192.168.0.5:5555): " ip
adb connect $ip

read -p "Pressione ENTER para continuar..."

risk=0
hash_dir="hashes"
mkdir -p $hash_dir

while true
do
clear
echo "============== MENU =============="
echo "1 - Free Fire Normal"
echo "2 - Free Fire MAX"
echo "3 - Free Fire Amazon"
echo "4 - Ver Score"
echo "5 - Sair"
echo "=================================="
echo ""

read -p "Escolha: " op

case $op in

1) package="com.dts.freefireth" ;;
2) package="com.dts.freefiremax" ;;
3) package="com.dts.freefireamazon" ;;
4)
    echo "========= SCORE ========="
    if [ $risk -eq 0 ]; then
      echo "🥹 QUE ORGULHO VC JOGANDO LIMPO"
    elif [ $risk -le 2 ]; then
      echo "⚠️ Risco Baixo"
    elif [ $risk -le 4 ]; then
      echo "⚠️ Risco Médio"
    else
      echo "🚨 ARQUIVOS MODIFICADOS!"
    fi
    echo "Pontuação: $risk"
    echo ""
    echo "OBRIGADO POR USAR MEDINAHZ DETECTOR"
    read -p "ENTER para voltar..."
    continue
    ;;
5) exit ;;
*) echo "Opção inválida"; sleep 1; continue ;;
esac

echo ""
echo "Verificando APK..."

path=$(adb shell pm path $package | sed 's/package://g' | tr -d '\r')

if [ -z "$path" ]; then
  echo "Aplicativo não encontrado."
  risk=$((risk+1))
else
  adb pull $path temp.apk > /dev/null

  current_hash=$(sha256sum temp.apk | awk '{print $1}')
  hash_file="$hash_dir/$package.hash"

  if [ ! -f "$hash_file" ]; then
    echo $current_hash > $hash_file
    echo "Hash base salvo como oficial."
  else
    base_hash=$(cat $hash_file)

    if [ "$current_hash" != "$base_hash" ]; then
      echo "🚨 APK MODIFICADO!"
      risk=$((risk+3))
    else
      echo "✅ APK íntegro."
    fi
  fi

  rm temp.apk
fi

echo ""
echo "Verificando ROOT..."
adb shell which su > /dev/null 2>&1

if [ $? -eq 0 ]; then
  echo "🚨 ROOT DETECTADO"
  risk=$((risk+2))
else
  echo "Sem root detectado."
fi

echo ""
read -p "ENTER para voltar ao menu..."

done
