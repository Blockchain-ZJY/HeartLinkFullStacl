# HeartLink 部署到 Monad 测试网指南

本指南将帮你将 HeartLink 合约部署到 Monad 测试网络。

## 🛠️ 前置准备

### 1. 安装和配置

确保你已经安装了：
- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- Git

```bash
# 检查Foundry版本
forge --version
cast --version
```

### 2. 获取 Monad 测试网代币

访问 [Monad Faucet](https://testnet.monad.xyz/) 获取测试代币：
- 输入你的钱包地址
- 完成人机验证
- 点击 "Get Testnet MON"
- 每12小时可领取一次

### 3. 配置钱包

#### 自动添加网络
访问 [monadtestnet.phantom.com](https://monadtestnet.phantom.com) 自动添加网络配置

#### 手动添加网络
- 网络名称：Monad Testnet
- RPC URL：`https://testnet-rpc.monad.xyz/`
- 链 ID：10143
- 货币符号：MON
- 区块浏览器：`https://testnet.monadexplorer.com/`

## 🚀 部署步骤

### 1. 克隆并进入项目目录

```bash
cd C:\Users\wj\Desktop\HeartLink\contracts
```

### 2. 安装依赖

```bash
forge install
```

### 3. 配置环境变量

创建 `.env` 文件：

```bash
# .env 文件内容
PRIVATE_KEY=你的私钥（不要包含0x前缀）
MONAD_RPC_URL=https://testnet-rpc.monad.xyz/
ETHERSCAN_API_KEY=（可选，用于验证合约）
```

### 4. 部署合约

#### 方法一：使用 Makefile（推荐）

```bash
# 查看所有 Monad 相关命令
make help-monad

# 检查网络连接
make check-monad

# 检查账户余额
make balance-monad ACCOUNT_ADDRESS=你的钱包地址

# 部署到 Monad 测试网
make deploy-monad PRIVATE_KEY=你的私钥

# 或使用环境变量部署
make deploy-monad-env
```

#### 方法二：使用 Forge 脚本

```bash
forge script script/DeployToMonad.s.sol:DeployToMonad --rpc-url https://testnet-rpc.monad.xyz/ --private-key $PRIVATE_KEY --broadcast --verify
```

#### 方法三：使用通用部署脚本

```bash
forge script script/DeployHeartLink.s.sol:DeployHeartLink --rpc-url monad_testnet --private-key $PRIVATE_KEY --broadcast
```

### 5. 验证部署

部署成功后，你会看到类似输出：

```
✅ Deployment completed successfully!
===========================================
📋 Deployment Summary:
HeartLink Contract: 0x1234567890123456789012345678901234567890
Price Feed: 0xabcdefabcdefabcdefabcdefabcdefabcdefabcd
Network: Monad Testnet
Block Explorer: https://monad-testnet.socialscan.io/
===========================================
```

## 🔍 验证和测试

### 1. 在区块浏览器中查看

访问 [Monad 测试网浏览器](https://testnet.monadexplorer.com/) 搜索你的合约地址

### 2. 使用 Cast 进行合约交互

```bash
# 查看合约所有者
cast call [合约地址] "getOwner()" --rpc-url monad_testnet

# 查看最低USD要求
cast call [合约地址] "MINIMUM_USD()" --rpc-url monad_testnet

# 查看价格预言机地址
cast call [合约地址] "getPriceFeed()" --rpc-url monad_testnet
```

### 3. 测试功能

```bash
# 申请成为受益人
cast send [合约地址] "applyAsRecipient(string,string,string)" "需要帮助的理由" "医疗" "QmSomeIPFSHash" --private-key $PRIVATE_KEY --rpc-url monad_testnet

# 批准受益人（需要是合约所有者）
cast send [合约地址] "approveRecipient(address)" [受益人地址] --private-key $PRIVATE_KEY --rpc-url monad_testnet

# 向受益人捐赠
cast send [合约地址] "fund(address,string)" [受益人地址] "祝你好运！" --value 0.01ether --private-key $PRIVATE_KEY --rpc-url monad_testnet
```

## 📁 重要文件

- `script/DeployToMonad.s.sol` - Monad专用部署脚本
- `script/HelperConfig.s.sol` - 网络配置文件
- `foundry.toml` - Foundry配置
- `.env` - 环境变量配置

## 🚨 安全注意事项

1. **私钥安全**：
   - 不要将私钥提交到版本控制
   - 使用环境变量存储私钥
   - 定期更换私钥

2. **测试网使用**：
   - 仅在测试网上使用测试代币
   - 不要在测试网上使用真实资产

3. **合约验证**：
   - 部署后务必验证合约功能
   - 检查所有权和权限设置

## 🛠️ 故障排除

### 常见问题

1. **Gas 不足**
   ```bash
   # 获取更多测试代币
   # 访问 https://testnet.monad.xyz/
   ```

2. **网络连接问题**
   ```bash
   # 检查RPC连接
   cast block-number --rpc-url monad_testnet
   ```

3. **私钥格式错误**
   ```bash
   # 确保私钥不包含0x前缀
   # 确保私钥是64位十六进制字符串
   ```

## 📞 支持

如果遇到问题：
1. 检查 [Monad 官方文档](https://monad.xyz/docs)
2. 查看 [Foundry 文档](https://book.getfoundry.sh/)
3. 在项目 GitHub 上提交 Issue

## 🎉 部署完成

恭喜！你已经成功将 HeartLink 合约部署到 Monad 测试网。现在可以：

1. 更新前端配置以连接到 Monad 测试网
2. 测试完整的 DApp 功能
3. 邀请用户在测试网上体验你的应用

---

**下一步**：更新前端配置以连接到新部署的合约地址！
