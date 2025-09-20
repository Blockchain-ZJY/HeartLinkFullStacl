#!/bin/bash

# HTTPS 配置诊断脚本

SERVER_IP="8.137.48.231"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🔍 HTTPS 配置诊断报告${NC}"
echo "服务器: $SERVER_IP"
echo "时间: $(date)"
echo "=================================="

# 1. 检查基本网络连接
echo -e "\n${YELLOW}1. 基本网络连接${NC}"
if ping -c 3 "$SERVER_IP" &>/dev/null; then
    echo -e "${GREEN}✅ 服务器网络可达${NC}"
else
    echo -e "${RED}❌ 服务器网络不可达${NC}"
fi

# 2. 检查端口开放状态
echo -e "\n${YELLOW}2. 端口开放状态${NC}"
for port in 22 80 443 5009 5010; do
    if timeout 5 bash -c "</dev/tcp/$SERVER_IP/$port" &>/dev/null; then
        echo -e "${GREEN}✅ 端口 $port 开放${NC}"
    else
        echo -e "${RED}❌ 端口 $port 关闭或无响应${NC}"
    fi
done

# 3. 检查 HTTP 访问
echo -e "\n${YELLOW}3. HTTP 访问测试${NC}"
HTTP_RESPONSE=$(curl -s -w "%{http_code}" -o /dev/null "http://$SERVER_IP" --connect-timeout 10)
echo "HTTP 响应码: $HTTP_RESPONSE"
if [[ "$HTTP_RESPONSE" == "301" || "$HTTP_RESPONSE" == "200" ]]; then
    echo -e "${GREEN}✅ HTTP 访问正常${NC}"
else
    echo -e "${RED}❌ HTTP 访问异常${NC}"
fi

# 4. 检查 HTTPS 访问
echo -e "\n${YELLOW}4. HTTPS 访问测试${NC}"
HTTPS_RESPONSE=$(curl -k -s -w "%{http_code}" -o /dev/null "https://$SERVER_IP" --connect-timeout 10)
echo "HTTPS 响应码: $HTTPS_RESPONSE"
if [[ "$HTTPS_RESPONSE" == "200" ]]; then
    echo -e "${GREEN}✅ HTTPS 访问正常${NC}"
else
    echo -e "${RED}❌ HTTPS 访问异常${NC}"
fi

# 5. 检查 SSL 证书
echo -e "\n${YELLOW}5. SSL 证书检查${NC}"
if timeout 10 openssl s_client -connect "$SERVER_IP:443" -servername "$SERVER_IP" </dev/null &>/dev/null; then
    echo -e "${GREEN}✅ SSL 握手成功${NC}"
    
    # 获取证书详情
    CERT_DETAILS=$(echo | timeout 10 openssl s_client -connect "$SERVER_IP:443" -servername "$SERVER_IP" 2>/dev/null | openssl x509 -noout -subject -dates 2>/dev/null)
    if [[ -n "$CERT_DETAILS" ]]; then
        echo "证书详情:"
        echo "$CERT_DETAILS"
    fi
else
    echo -e "${RED}❌ SSL 握手失败${NC}"
fi

# 6. 检查具体的 IPFS API
echo -e "\n${YELLOW}6. IPFS API 测试${NC}"
# 原始端口
echo "测试原始 IPFS API (端口 5009):"
IPFS_ORIG=$(curl -s -w "%{http_code}" -o /dev/null -X POST "http://$SERVER_IP:5009/api/v0/version" --connect-timeout 5)
echo "响应码: $IPFS_ORIG"

# HTTPS 代理
echo "测试 HTTPS 代理 IPFS API:"
IPFS_HTTPS=$(curl -k -s -w "%{http_code}" -o /dev/null -X POST "https://$SERVER_IP/api/v0/version" --connect-timeout 5)
echo "响应码: $IPFS_HTTPS"

if [[ "$IPFS_HTTPS" == "200" ]]; then
    echo -e "${GREEN}✅ IPFS API 通过 HTTPS 正常工作${NC}"
else
    echo -e "${RED}❌ IPFS API 通过 HTTPS 无法访问${NC}"
fi

# 7. 检查 IPFS Gateway
echo -e "\n${YELLOW}7. IPFS Gateway 测试${NC}"
# 原始端口
echo "测试原始 IPFS Gateway (端口 5010):"
GATEWAY_ORIG=$(curl -s -w "%{http_code}" -o /dev/null "http://$SERVER_IP:5010/ipfs/QmT78zSuBmuS4z925WZfrqQ1qHaJ56DQaTfyMUF7F8ff5o" --connect-timeout 5)
echo "响应码: $GATEWAY_ORIG"

# HTTPS 代理
echo "测试 HTTPS 代理 IPFS Gateway:"
GATEWAY_HTTPS=$(curl -k -s -w "%{http_code}" -o /dev/null "https://$SERVER_IP/ipfs/QmT78zSuBmuS4z925WZfrqQ1qHaJ56DQaTfyMUF7F8ff5o" --connect-timeout 5)
echo "响应码: $GATEWAY_HTTPS"

if [[ "$GATEWAY_HTTPS" == "200" ]]; then
    echo -e "${GREEN}✅ IPFS Gateway 通过 HTTPS 正常工作${NC}"
else
    echo -e "${RED}❌ IPFS Gateway 通过 HTTPS 无法访问${NC}"
fi

# 8. 浏览器兼容性测试
echo -e "\n${YELLOW}8. 浏览器兼容性${NC}"
echo "请在浏览器中手动测试以下链接:"
echo "1. https://$SERVER_IP (查看是否有证书警告)"
echo "2. https://$SERVER_IP/health (应显示 'OK')"
echo "3. https://$SERVER_IP/api/v0/version (应显示 IPFS 版本信息)"

# 9. 生成解决建议
echo -e "\n${BLUE}🛠️  解决建议${NC}"

if [[ "$HTTP_RESPONSE" != "200" && "$HTTP_RESPONSE" != "301" ]]; then
    echo -e "${RED}问题: HTTP 服务未正常运行${NC}"
    echo "解决方案:"
    echo "1. 检查 Nginx 是否安装并运行: systemctl status nginx"
    echo "2. 重新运行配置脚本: ./setup-ip-https.sh"
fi

if [[ "$HTTPS_RESPONSE" != "200" ]]; then
    echo -e "${RED}问题: HTTPS 服务未正常运行${NC}"
    echo "解决方案:"
    echo "1. 检查 SSL 证书: ls -la /etc/nginx/ssl/"
    echo "2. 检查 Nginx 配置: nginx -t"
    echo "3. 查看错误日志: tail -f /var/log/nginx/error.log"
fi

if [[ "$IPFS_ORIG" != "200" ]]; then
    echo -e "${RED}问题: 原始 IPFS 服务未运行${NC}"
    echo "解决方案:"
    echo "1. 启动 IPFS 节点: ipfs daemon"
    echo "2. 检查 IPFS 配置: ipfs config show"
fi

echo -e "\n${BLUE}详细调试信息${NC}"
echo "如果问题持续，请提供以下信息:"
echo "1. 服务器系统版本: cat /etc/os-release"
echo "2. Nginx 状态: systemctl status nginx"
echo "3. IPFS 进程: ps aux | grep ipfs"
echo "4. 防火墙状态: ufw status 或 firewall-cmd --list-all"
echo "5. 端口监听: netstat -tlnp | grep ':443\\|:80\\|:5009\\|:5010'"

echo -e "\n${GREEN}诊断完成！${NC}"
