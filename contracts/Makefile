-include .env

.PHONY: all test clean deploy fund help install snapshot format anvil zktest deploy-monad check-monad balance-monad

DEFAULT_ANVIL_KEY := 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

DEFAULT_MONAD_KEY := d31781d809407e8ee153b7af0e6cfed653dd2b48319e309de8837588f07fd9f1


all: clean remove install update build

# Clean the repo
clean  :; forge clean


build:; forge build

test :; forge test

snapshot :; forge snapshot

format :; forge fmt



deploy:
	@forge script script/DeployHeartLink.s.sol:DeployHeartLink $(NETWORK_ARGS)

NETWORK_ARGS := --rpc-url http://localhost:8545 --private-key $(DEFAULT_ANVIL_KEY) --broadcast


# deploying to monad testnet
deploy-monad:
	@forge script script/DeployToMonad.s.sol:DeployToMonad --rpc-url https://testnet-rpc.monad.xyz/ --private-key $(PRIVATE_KEY) --broadcast --verify

# deploying to monad with default key (for testing)
deploy-monad-default:
	@forge script script/DeployToMonad.s.sol:DeployToMonad --rpc-url https://testnet-rpc.monad.xyz/ --private-key $(DEFAULT_MONAD_KEY) --broadcast

# deploying to monad using environment variables
deploy-monad-env:
	@forge script script/DeployToMonad.s.sol:DeployToMonad --rpc-url $(MONAD_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast

# verify monad deployment
verify-monad:
	@forge verify-contract $(CONTRACT_ADDRESS) src/HeartLink.sol:HeartLink --rpc-url https://testnet-rpc.monad.xyz/ --constructor-args $(CONSTRUCTOR_ARGS)

# check monad network connection
check-monad:
	@echo "🌐 Checking Monad Testnet connection..."
	@cast block-number --rpc-url https://testnet-rpc.monad.xyz/
	@echo "✅ Connected to Monad Testnet"

# check account balance on monad
balance-monad:
	@echo "💰 Checking account balance on Monad Testnet..."
	@cast balance $(ACCOUNT_ADDRESS) --rpc-url https://testnet-rpc.monad.xyz/

# check default account balance on monad
balance-monad-default:
	@echo "💰 Checking default account balance on Monad Testnet..."
	@cast balance $(shell cast wallet address --private-key $(DEFAULT_MONAD_KEY)) --rpc-url https://testnet-rpc.monad.xyz/

# interact with deployed contract on monad
call-monad:
	@cast call $(CONTRACT_ADDRESS) "$(FUNCTION_SIGNATURE)" --rpc-url https://testnet-rpc.monad.xyz/

# send transaction to monad contract
send-monad:
	@cast send $(CONTRACT_ADDRESS) "$(FUNCTION_SIGNATURE)" $(FUNCTION_ARGS) --private-key $(PRIVATE_KEY) --rpc-url https://testnet-rpc.monad.xyz/

# send transaction using default key
send-monad-default:
	@cast send $(CONTRACT_ADDRESS) "$(FUNCTION_SIGNATURE)" $(FUNCTION_ARGS) --private-key $(DEFAULT_MONAD_KEY) --rpc-url https://testnet-rpc.monad.xyz/

# show default monad account address
address-monad-default:
	@echo "🔑 Default Monad Account Address:"
	@cast wallet address --private-key $(DEFAULT_MONAD_KEY)

# get monad testnet tokens from faucet (manual step reminder)
faucet-monad:
	@echo "🚰 To get Monad testnet tokens:"
	@echo "Visit: https://testnet.monad.xyz/"
	@echo "Enter your address: $(ACCOUNT_ADDRESS)"
	@echo "Complete captcha and click 'Get Testnet MON'"

# get tokens for default account
faucet-monad-default:
	@echo "🚰 To get Monad testnet tokens for default account:"
	@echo "Visit: https://testnet.monad.xyz/"
	@echo "Enter your address: $(shell cast wallet address --private-key $(DEFAULT_MONAD_KEY))"
	@echo "Complete captcha and click 'Get Testnet MON'"

# show help for monad commands
help-monad:
	@echo "🔥 Monad Testnet Commands:"
	@echo ""
	@echo "🚀 Deployment:"
	@echo "  make deploy-monad         - Deploy with custom private key"
	@echo "  make deploy-monad-default - Deploy with default test key"
	@echo "  make deploy-monad-env     - Deploy using environment variables"
	@echo "  make verify-monad         - Verify deployed contract"
	@echo ""
	@echo "🔍 Network & Account:"
	@echo "  make check-monad          - Check network connection"
	@echo "  make address-monad-default- Show default account address"
	@echo "  make balance-monad        - Check custom account balance"
	@echo "  make balance-monad-default- Check default account balance"
	@echo ""
	@echo "💧 Faucet:"
	@echo "  make faucet-monad         - Get faucet info for custom address"
	@echo "  make faucet-monad-default - Get faucet info for default address"
	@echo ""
	@echo "📞 Contract Interaction:"
	@echo "  make call-monad           - Call contract function (read)"
	@echo "  make send-monad           - Send transaction with custom key"
	@echo "  make send-monad-default   - Send transaction with default key"
	@echo ""
	@echo "📋 Required environment variables:"
	@echo "  PRIVATE_KEY              - Your private key (without 0x)"
	@echo "  MONAD_RPC_URL            - https://testnet-rpc.monad.xyz/"
	@echo "  CONTRACT_ADDRESS         - Deployed contract address"
	@echo "  ACCOUNT_ADDRESS          - Your wallet address"
	@echo "  FUNCTION_SIGNATURE       - Function to call (e.g., 'getOwner()')"
	@echo "  FUNCTION_ARGS            - Function arguments"
	@echo ""
	@echo "🌐 Network Info:"
	@echo "  RPC URL: https://testnet-rpc.monad.xyz/"
	@echo "  Chain ID: 10143"
	@echo "  Explorer: https://testnet.monadexplorer.com/"
	@echo "  Default Test Key: $(DEFAULT_MONAD_KEY)"
