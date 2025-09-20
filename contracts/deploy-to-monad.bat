@echo off
echo ==========================================
echo    HeartLink Monad 测试网部署脚本
echo ==========================================
echo.

:: 检查环境
echo 🔍 检查部署环境...

:: 检查Foundry
forge --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ 错误: 未找到Foundry，请先安装 https://book.getfoundry.sh/
    pause
    exit /b 1
)
echo ✅ Foundry 已安装

:: 检查环境变量文件
if not exist ".env" (
    echo ❌ 错误: 未找到.env文件
    echo.
    echo 请创建.env文件并添加以下内容：
    echo PRIVATE_KEY=你的私钥（不含0x前缀）
    echo MONAD_RPC_URL=https://testnet-rpc.monad.xyz
    echo.
    pause
    exit /b 1
)
echo ✅ 环境配置文件存在

:: 加载环境变量
for /f "delims=" %%x in (.env) do (set "%%x")

:: 验证私钥
if "%PRIVATE_KEY%"=="" (
    echo ❌ 错误: PRIVATE_KEY 未设置
    pause
    exit /b 1
)
echo ✅ 私钥已配置

echo.
echo 🌐 连接到 Monad 测试网...
echo RPC URL: https://testnet-rpc.monad.xyz
echo Chain ID: 10143

:: 检查网络连接
cast block-number --rpc-url monad_testnet >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ 错误: 无法连接到Monad测试网
    echo 请检查网络连接和RPC URL
    pause
    exit /b 1
)
echo ✅ 网络连接正常

:: 检查账户余额
echo.
echo 💰 检查账户余额...
for /f %%i in ('cast balance %DEPLOYER_ADDRESS% --rpc-url monad_testnet') do set BALANCE=%%i
echo 当前余额: %BALANCE% wei

:: 确认部署
echo.
echo ⚠️  准备部署 HeartLink 合约到 Monad 测试网
echo 网络: Monad Testnet (Chain ID: 10143)
echo RPC: https://testnet-rpc.monad.xyz
echo.
set /p CONFIRM="确认继续部署? (y/N): "
if /i not "%CONFIRM%"=="y" (
    echo 部署已取消
    pause
    exit /b 0
)

echo.
echo 🚀 开始部署...
echo.

:: 执行部署
forge script script/DeployToMonad.s.sol:DeployToMonad --rpc-url monad_testnet --private-key %PRIVATE_KEY% --broadcast

if %errorlevel% equ 0 (
    echo.
    echo ✅ 部署成功完成！
    echo.
    echo 📋 后续步骤:
    echo 1. 在区块浏览器中验证: https://monad-testnet.socialscan.io/
    echo 2. 更新前端配置文件中的合约地址
    echo 3. 测试合约功能
    echo 4. 获取更多测试代币: https://testnet.monad.xyz/
    echo.
) else (
    echo.
    echo ❌ 部署失败！
    echo 请检查错误信息并重试
    echo.
)

pause
