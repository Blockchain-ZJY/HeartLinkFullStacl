#!/bin/bash

# HTTPS 配置测试脚本

SERVER_IP="8.137.48.231"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}🧪 测试 IPFS HTTPS 配置...${NC}"
echo "服务器: $SERVER_IP"
echo ""

# 测试 1: HTTPS 连接
echo -e "${YELLOW}测试 1: HTTPS 连接${NC}"
if curl -k -s -I "https://$SERVER_IP" | grep -q "HTTP"; then
    echo -e "${GREEN}✅ HTTPS 连接正常${NC}"
else
    echo -e "${RED}❌ HTTPS 连接失败${NC}"
fi

# 测试 2: 健康检查
echo -e "${YELLOW}测试 2: 健康检查${NC}"
HEALTH_RESPONSE=$(curl -k -s "https://$SERVER_IP/health")
if [[ "$HEALTH_RESPONSE" == "OK" ]]; then
    echo -e "${GREEN}✅ 健康检查通过${NC}"
else
    echo -e "${RED}❌ 健康检查失败: $HEALTH_RESPONSE${NC}"
fi

# 测试 3: IPFS API
echo -e "${YELLOW}测试 3: IPFS API${NC}"
API_RESPONSE=$(curl -k -s -X POST "https://$SERVER_IP/api/v0/version" 2>/dev/null)
if echo "$API_RESPONSE" | grep -q "Version"; then
    echo -e "${GREEN}✅ IPFS API 正常工作${NC}"
    VERSION=$(echo "$API_RESPONSE" | grep -o '"Version":"[^"]*"' | cut -d'"' -f4)
    echo "   API 版本: $VERSION"
else
    echo -e "${RED}❌ IPFS API 无响应${NC}"
fi

# 测试 4: IPFS 网关
echo -e "${YELLOW}测试 4: IPFS 网关${NC}"
# 使用一个已知的测试文件
TEST_CID="QmT78zSuBmuS4z925WZfrqQ1qHaJ56DQaTfyMUF7F8ff5o"
GATEWAY_CODE=$(curl -k -s -w "%{http_code}" "https://$SERVER_IP/ipfs/$TEST_CID" -o /dev/null)
if [[ "$GATEWAY_CODE" == "200" ]]; then
    echo -e "${GREEN}✅ IPFS 网关正常工作${NC}"
else
    echo -e "${RED}❌ IPFS 网关响应码: $GATEWAY_CODE${NC}"
fi

# 测试 5: 检查服务状态
echo -e "${YELLOW}测试 5: 服务状态${NC}"
if systemctl is-active --quiet nginx; then
    echo -e "${GREEN}✅ Nginx 服务运行正常${NC}"
else
    echo -e "${RED}❌ Nginx 服务未运行${NC}"
fi

# 测试 6: 证书信息
echo -e "${YELLOW}测试 6: 证书信息${NC}"
CERT_INFO=$(echo | openssl s_client -servername "$SERVER_IP" -connect "$SERVER_IP:443" 2>/dev/null | openssl x509 -noout -dates 2>/dev/null)
if [[ -n "$CERT_INFO" ]]; then
    echo -e "${GREEN}✅ SSL 证书有效${NC}"
    echo "$CERT_INFO"
else
    echo -e "${RED}❌ 无法获取证书信息${NC}"
fi

echo ""
echo -e "${YELLOW}📋 配置摘要:${NC}"
echo "HTTPS 根地址: https://$SERVER_IP"
echo "IPFS API: https://$SERVER_IP/api/v0"
echo "IPFS 网关: https://$SERVER_IP/ipfs/"
echo ""
echo -e "${YELLOW}🔧 前端配置:${NC}"
echo "const IPFS_API_URL = 'https://$SERVER_IP/api/v0'"
echo "const IPFS_GATEWAY_URL = 'https://$SERVER_IP/ipfs'"
echo ""

if [[ "$1" == "--local" ]]; then
    echo -e "${YELLOW}💡 本地测试提示:${NC}"
    echo "1. 在浏览器中访问: https://$SERVER_IP"
    echo "2. 接受证书警告（自签名证书）"
    echo "3. 重新部署你的 Vercel 应用"
fi

echo -e "${GREEN}🎉 测试完成！${NC}"
