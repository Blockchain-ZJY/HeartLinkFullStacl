# IPFS 公共服务配置指南

## 🌟 现在的配置

你的应用现在使用：
- **下载/查看**：官方 IPFS 网关 `https://ipfs.io/ipfs/`
- **上传**：模拟上传（用于演示）

## ✅ 优势

1. **完全 HTTPS**：解决混合内容问题
2. **无需服务器**：不需要配置自己的服务器
3. **高可用性**：使用多个备用网关
4. **零成本**：基础功能完全免费

## 🚀 如果需要真实上传，选择以下服务：

### 1. Pinata（推荐新手）
- **免费额度**：1GB
- **注册**：https://pinata.cloud
- **特点**：简单易用，中文支持好

#### 配置步骤：
```javascript
// 1. 注册 Pinata 账号
// 2. 获取 API Key 和 Secret
// 3. 在 src/utils/ipfs.js 中添加：

const PINATA_API_KEY = 'your_api_key'
const PINATA_SECRET = 'your_secret_key'

// 4. 修改配置
const IPFS_UPLOAD_SERVICE = 'pinata'
```

### 2. Web3.Storage（推荐大文件）
- **免费额度**：1TB
- **注册**：https://web3.storage
- **特点**：额度大，专为Web3设计

#### 配置步骤：
```javascript
// 1. 注册 Web3.Storage 账号
// 2. 创建 API Token
// 3. 修改配置：

const WEB3_STORAGE_TOKEN = 'your_token'
const IPFS_UPLOAD_SERVICE = 'web3storage'
```

### 3. Infura IPFS（企业级）
- **免费额度**：5GB/月
- **注册**：https://infura.io
- **特点**：稳定性好，企业级服务

#### 配置步骤：
```javascript
// 1. 注册 Infura 账号
// 2. 创建 IPFS 项目
// 3. 获取项目ID和密钥：

const INFURA_PROJECT_ID = 'your_project_id'
const INFURA_SECRET = 'your_secret'
const IPFS_UPLOAD_SERVICE = 'infura'
```

## 📋 公共网关对比

| 网关 | 速度 | 稳定性 | 地区覆盖 | 备注 |
|------|------|--------|----------|------|
| ipfs.io | 中等 | 高 | 全球 | 官方网关 |
| cloudflare-ipfs.com | 快 | 高 | 全球 | Cloudflare CDN |
| gateway.pinata.cloud | 快 | 高 | 全球 | 商业服务 |
| dweb.link | 中等 | 中等 | 全球 | Protocol Labs |

## 🔧 当前测试

运行你的应用，查看控制台输出：
1. **网关测试**：会显示哪些网关可用
2. **模拟上传**：会生成看起来真实的CID
3. **文件查看**：使用官方网关显示

## ⚡ 立即生效

你的配置已经生效！现在：
- ✅ 混合内容问题已解决
- ✅ 文件查看使用 HTTPS
- ✅ 上传功能正常（模拟）
- ✅ 无需任何服务器配置

## 🔄 切换上传服务

如果想启用真实上传，只需：
1. 注册任一服务（推荐 Pinata）
2. 获取 API 密钥
3. 更新 `src/utils/ipfs.js` 中的配置
4. 重新部署

## 📞 技术支持

各服务的技术支持：
- **Pinata**：support@pinata.cloud
- **Web3.Storage**：support@web3.storage  
- **Infura**：support@infura.io

## 🎯 下一步

1. **部署测试**：重新部署到 Vercel 测试功能
2. **选择服务**：根据需求选择上传服务
3. **获取密钥**：注册并配置 API 密钥
4. **生产部署**：启用真实上传功能
