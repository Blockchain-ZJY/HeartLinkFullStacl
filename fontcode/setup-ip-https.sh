#!/bin/bash

# 为IP地址配置HTTPS的脚本
# 注意：自签名证书浏览器会显示警告，但可以手动信任

set -e

echo "🔧 为 IP 地址配置 HTTPS..."

SERVER_IP="8.137.48.231"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 检查是否为 root
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}请使用 sudo 运行此脚本${NC}"
   exit 1
fi

echo -e "${YELLOW}1. 安装 Nginx...${NC}"
# 安装 Nginx
if command -v apt &> /dev/null; then
    apt update
    apt install -y nginx openssl
elif command -v yum &> /dev/null; then
    yum install -y epel-release
    yum install -y nginx openssl
elif command -v dnf &> /dev/null; then
    dnf install -y nginx openssl
else
    echo -e "${RED}无法确定包管理器${NC}"
    exit 1
fi

echo -e "${YELLOW}2. 创建 SSL 证书目录...${NC}"
mkdir -p /etc/nginx/ssl
cd /etc/nginx/ssl

echo -e "${YELLOW}3. 生成自签名证书...${NC}"
# 创建证书配置文件
cat > /tmp/cert.conf << EOF
[req]
distinguished_name = req_distinguished_name
x509_extensions = v3_req
prompt = no

[req_distinguished_name]
C = CN
ST = Beijing
L = Beijing
O = IPFS Server
CN = ${SERVER_IP}

[v3_req]
keyUsage = keyEncipherment, dataEncipherment
extendedKeyUsage = serverAuth
subjectAltName = @alt_names

[alt_names]
IP.1 = ${SERVER_IP}
EOF

# 生成私钥和证书
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout ipfs-server.key \
    -out ipfs-server.crt \
    -config /tmp/cert.conf

# 设置权限
chmod 600 ipfs-server.key
chmod 644 ipfs-server.crt

echo -e "${YELLOW}4. 创建 Nginx 配置...${NC}"
cat > /etc/nginx/sites-available/ipfs-https << 'EOF'
# IPFS HTTPS 配置（使用IP地址）

# HTTP 重定向到 HTTPS
server {
    listen 80;
    server_name _;
    return 301 https://$host$request_uri;
}

# HTTPS 服务器
server {
    listen 443 ssl http2;
    server_name _;

    # SSL 证书
    ssl_certificate /etc/nginx/ssl/ipfs-server.crt;
    ssl_certificate_key /etc/nginx/ssl/ipfs-server.key;

    # SSL 配置
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers ECDHE-RSA-AES128-GCM-SHA256:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-RSA-AES128-SHA256;
    ssl_prefer_server_ciphers off;
    ssl_session_cache shared:SSL:10m;
    ssl_session_timeout 10m;

    # 日志
    access_log /var/log/nginx/ipfs-https-access.log;
    error_log /var/log/nginx/ipfs-https-error.log;

    # IPFS API 代理 (5009 -> 443/api)
    location /api/ {
        proxy_pass http://127.0.0.1:5009/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        # CORS
        add_header Access-Control-Allow-Origin "*" always;
        add_header Access-Control-Allow-Methods "GET, POST, PUT, DELETE, OPTIONS" always;
        add_header Access-Control-Allow-Headers "DNT,User-Agent,X-Requested-With,If-Modified-Since,Cache-Control,Content-Type,Range" always;
        
        # OPTIONS 预检
        if ($request_method = 'OPTIONS') {
            add_header Access-Control-Allow-Origin "*";
            add_header Access-Control-Allow-Methods "GET, POST, PUT, DELETE, OPTIONS";
            add_header Access-Control-Allow-Headers "DNT,User-Agent,X-Requested-With,If-Modified-Since,Cache-Control,Content-Type,Range";
            add_header Content-Length 0;
            add_header Content-Type "text/plain charset=UTF-8";
            return 204;
        }
    }

    # IPFS Gateway 代理 (5010 -> 443/ipfs)
    location /ipfs/ {
        proxy_pass http://127.0.0.1:5010/ipfs/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        # 缓存
        proxy_cache_valid 200 1h;
        proxy_cache_valid 404 1m;
        
        # CORS
        add_header Access-Control-Allow-Origin "*" always;
        add_header Access-Control-Allow-Methods "GET, HEAD, OPTIONS" always;
    }

    # 根路径状态
    location = / {
        return 200 "IPFS HTTPS Gateway\nAPI: https://$host/api/v0\nGateway: https://$host/ipfs/";
        add_header Content-Type "text/plain; charset=utf-8";
    }

    # 健康检查
    location /health {
        return 200 "OK";
        add_header Content-Type "text/plain; charset=utf-8";
    }
}
EOF

echo -e "${YELLOW}5. 启用配置...${NC}"
# 禁用默认站点
if [ -L /etc/nginx/sites-enabled/default ]; then
    rm /etc/nginx/sites-enabled/default
fi

# 启用 IPFS HTTPS 站点
ln -sf /etc/nginx/sites-available/ipfs-https /etc/nginx/sites-enabled/

# 或者对于 CentOS/RHEL 系统
if [ -d /etc/nginx/conf.d ]; then
    cp /etc/nginx/sites-available/ipfs-https /etc/nginx/conf.d/ipfs-https.conf
fi

echo -e "${YELLOW}6. 测试配置...${NC}"
if nginx -t; then
    echo -e "${GREEN}Nginx 配置测试通过${NC}"
else
    echo -e "${RED}Nginx 配置错误${NC}"
    exit 1
fi

echo -e "${YELLOW}7. 配置防火墙...${NC}"
# 配置防火墙
if command -v ufw &> /dev/null; then
    ufw allow 22/tcp
    ufw allow 80/tcp
    ufw allow 443/tcp
    ufw --force enable
elif command -v firewall-cmd &> /dev/null; then
    firewall-cmd --permanent --add-service=ssh
    firewall-cmd --permanent --add-service=http
    firewall-cmd --permanent --add-service=https
    firewall-cmd --reload
fi

echo -e "${YELLOW}8. 启动服务...${NC}"
systemctl enable nginx
systemctl restart nginx

echo -e "${GREEN}🎉 HTTPS 配置完成！${NC}"
echo ""
echo "访问地址："
echo "- HTTPS 根目录: https://${SERVER_IP}"
echo "- IPFS API: https://${SERVER_IP}/api/v0"
echo "- IPFS Gateway: https://${SERVER_IP}/ipfs/"
echo ""
echo -e "${YELLOW}⚠️  注意事项：${NC}"
echo "1. 这是自签名证书，浏览器会显示安全警告"
echo "2. 需要手动点击「高级」→「继续访问」"
echo "3. 或者在浏览器中添加证书信任"
echo ""
echo "测试命令："
echo "curl -k https://${SERVER_IP}/health"
echo "curl -k https://${SERVER_IP}/api/v0/version"
