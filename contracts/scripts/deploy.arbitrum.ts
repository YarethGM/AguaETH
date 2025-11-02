import { ethers, run } from "hardhat";
import * as dotenv from "dotenv";

dotenv.config();

async function main() {
  console.log("🚀 Deploying AquaPay contracts to Arbitrum...\n");

  const [deployer] = await ethers.getSigners();
  console.log("Deploying with account:", deployer.address);
  console.log("Account balance:", ethers.formatEther(await ethers.provider.getBalance(deployer.address)), "ETH\n");

  // Direcciones de tokens en Arbitrum Goerli/Sepolia (ajustar según testnet)
  const USDC_ADDRESS = process.env.ARBITRUM_USDC_ADDRESS || "0x...";
  const DAI_ADDRESS = process.env.ARBITRUM_DAI_ADDRESS || "0x...";
  
  const initialTokens = [USDC_ADDRESS, DAI_ADDRESS].filter(addr => addr !== "0x...");

  // Deploy ArbitrumWaterPayment
  console.log("Deploying ArbitrumWaterPayment contract...");
  const ArbitrumWaterPayment = await ethers.getContractFactory("ArbitrumWaterPayment");
  const waterPayment = await ArbitrumWaterPayment.deploy(initialTokens);
  await waterPayment.waitForDeployment();
  const waterPaymentAddress = await waterPayment.getAddress();
  console.log("✅ ArbitrumWaterPayment deployed to:", waterPaymentAddress);

  // Deploy MigrationBridge
  console.log("\nDeploying MigrationBridge contract...");
  const MigrationBridge = await ethers.getContractFactory("MigrationBridge");
  
  // Necesitamos la dirección del contrato de Scroll después de deploy
  const SCROLL_WATER_PAYMENT = process.env.SCROLL_WATER_PAYMENT_ADDRESS || "0x...";
  const migrationBridge = await MigrationBridge.deploy(
    USDC_ADDRESS,
    SCROLL_WATER_PAYMENT,
    waterPaymentAddress
  );
  await migrationBridge.waitForDeployment();
  const migrationBridgeAddress = await migrationBridge.getAddress();
  console.log("✅ MigrationBridge deployed to:", migrationBridgeAddress);

  // Guardar addresses
  const deploymentInfo = {
    network: "arbitrumGoerli",
    chainId: 421613,
    deployedAt: new Date().toISOString(),
    deployer: deployer.address,
    contracts: {
      ArbitrumWaterPayment: waterPaymentAddress,
      MigrationBridge: migrationBridgeAddress,
    },
    tokens: {
      USDC: USDC_ADDRESS,
      DAI: DAI_ADDRESS,
    },
  };

  console.log("\n📋 Deployment Summary:");
  console.log(JSON.stringify(deploymentInfo, null, 2));

  // Verificar contratos
  if (process.env.ARBISCAN_API_KEY) {
    console.log("\n⏳ Waiting for block confirmations...");
    await new Promise(resolve => setTimeout(resolve, 30000));

    try {
      console.log("Verifying ArbitrumWaterPayment...");
      await run("verify:verify", {
        address: waterPaymentAddress,
        constructorArguments: [initialTokens],
        network: "arbitrumGoerli",
      });

      console.log("Verifying MigrationBridge...");
      await run("verify:verify", {
        address: migrationBridgeAddress,
        constructorArguments: [
          USDC_ADDRESS,
          SCROLL_WATER_PAYMENT,
          waterPaymentAddress,
        ],
        network: "arbitrumGoerli",
      });
    } catch (error) {
      console.error("Verification failed:", error);
    }
  }

  console.log("\n✅ Deployment complete!");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });

