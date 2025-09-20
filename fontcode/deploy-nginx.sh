#!/bin/bash

# Nginx IPFS 配置部署脚本
# 在服务器上运行此脚本

set -e  # 遇到错误时退出

echo "🚀 开始部署 IPFS Nginx 配置..."

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查是否为 root 用户
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}错误: 请使用 sudo 运行此脚本${NC}"
   exit 1
fi

# 获取域名（需要手动输入）
echo -e "${YELLOW}请输入你的域名 (例如: ipfs.example.com):${NC}"
read -r DOMAIN

if [[ -z "$DOMAIN" ]]; then
    echo -e "${RED}错误: 域名不能为空${NC}"
    exit 1
fi

echo -e "${GREEN}使用域名: $DOMAIN${NC}"

# 1. 检查并安装 Nginx
echo "📦 检查 Nginx 安装状态..."
if ! command -v nginx &> /dev/null; then
    echo "安装 Nginx..."
    if command -v apt &> /dev/null; then
        apt update
        apt install -y nginx
    elif command -v yum &> /dev/null; then
        yum install -y epel-release
        yum install -y nginx
    elif command -v dnf &> /dev/null; then
        dnf install -y nginx
    else
        echo -e "${RED}错误: 无法确定包管理器，请手动安装 Nginx${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}Nginx 已安装${NC}"
fi

# 2. 检查并安装 Certbot
echo "📦 检查 Certbot 安装状态..."
if ! command -v certbot &> /dev/null; then
    echo "安装 Certbot..."
    if command -v apt &> /dev/null; then
        apt install -y certbot python3-certbot-nginx
    elif command -v yum &> /dev/null; then
        yum install -y certbot python3-certbot-nginx
    elif command -v dnf &> /dev/null; then
        dnf install -y certbot python3-certbot-nginx
    else
        echo -e "${RED}错误: 无法安装 Certbot，请手动安装${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}Certbot 已安装${NC}"
fi

# 3. 备份现有配置（如果存在）
if [[ -f /etc/nginx/sites-available/ipfs ]]; then
    echo "📋 备份现有配置..."
    cp /etc/nginx/sites-available/ipfs /etc/nginx/sites-available/ipfs.backup.$(date +%Y%m%d_%H%M%S)
fi

# 4. 复制配置文件
echo "📝 部署 Nginx 配置..."
if [[ -f "ipfs-nginx.conf" ]]; then
    # 替换域名
    sed "s/your-domain.com/$DOMAIN/g" ipfs-nginx.conf > /tmp/ipfs-nginx-configured.conf
    
    # 复制到正确位置
    if [[ -d "/etc/nginx/sites-available" ]]; then
        # Ubuntu/Debian 系统
        cp /tmp/ipfs-nginx-configured.conf /etc/nginx/sites-available/ipfs
        
        # 启用站点
        if [[ ! -L "/etc/nginx/sites-enabled/ipfs" ]]; then
            ln -s /etc/nginx/sites-available/ipfs /etc/nginx/sites-enabled/
        fi
        
        # 移除默认站点（可选）
        if [[ -L "/etc/nginx/sites-enabled/default" ]]; then
            rm /etc/nginx/sites-enabled/default
        fi
    else
        # CentOS/RHEL 系统
        cp /tmp/ipfs-nginx-configured.conf /etc/nginx/conf.d/ipfs.conf
    fi
    
    rm /tmp/ipfs-nginx-configured.conf
else
    echo -e "${RED}错误: 找不到 ipfs-nginx.conf 文件${NC}"
    exit 1
fi

# 5. 测试 Nginx 配置
echo "🔧 测试 Nginx 配置..."
if nginx -t; then
    echo -e "${GREEN}Nginx 配置测试通过${NC}"
else
    echo -e "${RED}错误: Nginx 配置测试失败${NC}"
    exit 1
fi

# 6. 启动 Nginx
echo "🚀 启动 Nginx 服务..."
systemctl enable nginx
systemctl start nginx

# 7. 配置防火墙
echo "🔥 配置防火墙..."
if command -v ufw &> /dev/null; then
    ufw allow 22/tcp   # SSH
    ufw allow 80/tcp   # HTTP
    ufw allow 443/tcp  # HTTPS
    ufw --force enable
    echo -e "${GREEN}UFW 防火墙已配置${NC}"
elif command -v firewall-cmd &> /dev/null; then
    firewall-cmd --permanent --add-service=ssh
    firewall-cmd --permanent --add-service=http
    firewall-cmd --permanent --add-service=https
    firewall-cmd --reload
    echo -e "${GREEN}firewalld 防火墙已配置${NC}"
fi

# 8. 获取 SSL 证书
echo "🔒 获取 SSL 证书..."
echo -e "${YELLOW}请输入你的邮箱地址:${NC}"
read -r EMAIL

if [[ -z "$EMAIL" ]]; then
    echo -e "${RED}错误: 邮箱地址不能为空${NC}"
    exit 1
fi

# 获取证书
if certbot --nginx -d "$DOMAIN" --non-interactive --agree-tos --email "$EMAIL"; then
    echo -e "${GREEN}SSL 证书获取成功！${NC}"
else
    echo -e "${RED}错误: SSL 证书获取失败${NC}"
    echo "请检查:"
    echo "1. 域名是否正确解析到此服务器"
    echo "2. 80 端口是否可以访问"
    echo "3. 防火墙设置是否正确"
    exit 1
fi

# 9. 设置自动续期
echo "🔄 设置证书自动续期..."
(crontab -l 2>/dev/null; echo "0 12 * * * /usr/bin/certbot renew --quiet") | crontab -

# 10. 重启 Nginx
systemctl reload nginx

echo -e "${GREEN}🎉 部署完成！${NC}"
echo ""
echo "配置信息:"
echo "- 域名: https://$DOMAIN"
echo "- IPFS API: https://$DOMAIN/api/v0"
echo "- IPFS 网关: https://$DOMAIN/ipfs/"
echo ""
echo "测试命令:"
echo "curl -I https://$DOMAIN"
echo "curl https://$DOMAIN/api/v0/version"
echo ""
echo "现在你可以在前端代码中使用:"
echo "const IPFS_API_URL = 'https://$DOMAIN/api/v0'"
echo "const IPFS_GATEWAY_URL = 'https://$DOMAIN/ipfs'"
