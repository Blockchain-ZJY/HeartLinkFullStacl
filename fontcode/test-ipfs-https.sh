#!/bin/bash

# IPFS HTTPS 配置测试脚本

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 域名（需要替换）
DOMAIN="你的域名.com"  # 替换为实际域名

echo -e "${YELLOW}🧪 测试 IPFS HTTPS 配置...${NC}"
echo "域名: $DOMAIN"
echo ""

# 测试 1: 基本 HTTPS 连接
echo -e "${YELLOW}测试 1: HTTPS 连接${NC}"
if curl -s -I "https://$DOMAIN" | grep -q "200 OK"; then
    echo -e "${GREEN}✅ HTTPS 连接正常${NC}"
else
    echo -e "${RED}❌ HTTPS 连接失败${NC}"
fi

# 测试 2: SSL 证书
echo -e "${YELLOW}测试 2: SSL 证书${NC}"
if curl -s -I "https://$DOMAIN" >/dev/null 2>&1; then
    echo -e "${GREEN}✅ SSL 证书有效${NC}"
else
    echo -e "${RED}❌ SSL 证书问题${NC}"
fi

# 测试 3: IPFS API
echo -e "${YELLOW}测试 3: IPFS API${NC}"
API_RESPONSE=$(curl -s -X POST "https://$DOMAIN/api/v0/version" 2>/dev/null)
if echo "$API_RESPONSE" | grep -q "Version"; then
    echo -e "${GREEN}✅ IPFS API 正常工作${NC}"
    echo "API 版本: $(echo "$API_RESPONSE" | grep -o '"Version":"[^"]*"' | cut -d'"' -f4)"
else
    echo -e "${RED}❌ IPFS API 无法访问${NC}"
fi

# 测试 4: IPFS 网关
echo -e "${YELLOW}测试 4: IPFS 网关${NC}"
# 使用一个已知的 IPFS 文件进行测试
TEST_CID="QmT78zSuBmuS4z925WZfrqQ1qHaJ56DQaTfyMUF7F8ff5o"  # 这是一个小的 "hello world" 文件
GATEWAY_RESPONSE=$(curl -s -w "%{http_code}" "https://$DOMAIN/ipfs/$TEST_CID" -o /dev/null)
if [[ "$GATEWAY_RESPONSE" == "200" ]]; then
    echo -e "${GREEN}✅ IPFS 网关正常工作${NC}"
else
    echo -e "${RED}❌ IPFS 网关无法访问 (HTTP $GATEWAY_RESPONSE)${NC}"
fi

# 测试 5: CORS 配置
echo -e "${YELLOW}测试 5: CORS 配置${NC}"
CORS_RESPONSE=$(curl -s -H "Origin: https://your-frontend-domain.com" -H "Access-Control-Request-Method: POST" -H "Access-Control-Request-Headers: Content-Type" -X OPTIONS "https://$DOMAIN/api/v0/version" -w "%{http_code}" -o /dev/null)
if [[ "$CORS_RESPONSE" == "204" ]]; then
    echo -e "${GREEN}✅ CORS 配置正确${NC}"
else
    echo -e "${RED}❌ CORS 配置可能有问题 (HTTP $CORS_RESPONSE)${NC}"
fi

echo ""
echo -e "${YELLOW}📊 配置摘要:${NC}"
echo "API 端点: https://$DOMAIN/api/v0"
echo "网关端点: https://$DOMAIN/ipfs/"
echo "健康检查: https://$DOMAIN/health"
echo ""
echo -e "${YELLOW}🔧 前端配置:${NC}"
echo "const IPFS_API_URL = 'https://$DOMAIN/api/v0'"
echo "const IPFS_GATEWAY_URL = 'https://$DOMAIN/ipfs'"
echo ""

# 测试 6: 检查服务器状态
echo -e "${YELLOW}测试 6: 服务器状态${NC}"
echo "检查 Nginx 状态..."
if systemctl is-active --quiet nginx; then
    echo -e "${GREEN}✅ Nginx 服务运行正常${NC}"
else
    echo -e "${RED}❌ Nginx 服务未运行${NC}"
fi

echo ""
echo -e "${GREEN}🎉 测试完成！${NC}"
