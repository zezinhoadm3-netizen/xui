#!/bin/bash
# NOME: setup_producao.sh
# DESCRIÇÃO: Automação total para novo servidor XUI.ONE 1.5.12

echo "#####################################################"
echo "#      INICIANDO SETUP DO SERVIDOR DE PRODUÇÃO      #"
echo "#####################################################"

# 1. Instalação de dependências do sistema
apt-get update
apt-get install -y ffmpeg git python3 mysql-server libcurl4 libwebpmux3 libwebp7

# 2. Otimização do MySQL para suportar o banco de 3.7GB
# Isso evita quedas de conexão durante a migração
echo "Otimizando MySQL..."
cat <<EOF >> /etc/mysql/mysql.conf.d/mysqld.cnf
[mysqld]
max_allowed_packet = 512M
innodb_buffer_pool_size = 2G
wait_timeout = 28800
interactive_timeout = 28800
EOF
systemctl restart mysql

# 3. Download do SEU repositório Git
# Usando uma pasta separada para não misturar com os arquivos de sistema
cd /root
git clone https://github.com/zezinhoadm3-netizen/xui.git xui_custom_repo
cd xui_custom_repo

# 4. Execução do instalador oficial do XUI
# Note que chamamos o arquivo original por aqui
chmod +x install.python3
python3 install.python3

# 5. Aplicação do Crack e Ajuste de Binários
# Essencial para sair do STATUS_FAILED e evitar o "Starting"
echo "Finalizando com Crack e permissões de FFmpeg..."
bash /root/xui_custom_repo/install-crack.sh

# Link simbólico para o motor de vídeo
mkdir -p /home/xui/bin
ln -sf /usr/bin/ffmpeg /home/xui/bin/ffmpeg
ln -sf /usr/bin/ffprobe /home/xui/bin/ffprobe
chown -R xui:xui /home/xui/

# 6. Reinicialização dos serviços
/home/xui/status restart

echo "#####################################################"
echo "#   SETUP CONCLUÍDO! SISTEMA PRONTO PARA USO        #"
echo "#####################################################"
