import { ethers, run } from "hardhat";
import * as dotenv from "dotenv";

dotenv.config();

async function main() {
  console.log("🚀 Deploying AquaPay contracts to Scroll Sepolia...\n");

  const [deployer] = await ethers.getSigners();
  console.log("Deploying with account:", deployer.address);
  console.log("Account balance:", ethers.formatEther(await ethers.provider.getBalance(deployer.address)), "ETH\n");

  // Direcciones de tokens en Scroll Sepolia (ajustar según testnet)
  const USDC_ADDRESS = process.env.SCROLL_USDC_ADDRESS || "0x..."; // Testnet USDC
  const DAI_ADDRESS = process.env.SCROLL_DAI_ADDRESS || "0x...";   // Testnet DAI

  // Deploy WaterPayment
  console.log("Deploying WaterPayment contract...");
  const WaterPayment = await ethers.getContractFactory("WaterPayment");
  const waterPayment = await WaterPayment.deploy(USDC_ADDRESS, DAI_ADDRESS);
  await waterPayment.waitForDeployment();
  const waterPaymentAddress = await waterPayment.getAddress();
  console.log("✅ WaterPayment deployed to:", waterPaymentAddress);

  // Deploy Microcredit
  console.log("\nDeploying Microcredit contract...");
  const Microcredit = await ethers.getContractFactory("Microcredit");
  const microcredit = await Microcredit.deploy(USDC_ADDRESS);
  await microcredit.waitForDeployment();
  const microcreditAddress = await microcredit.getAddress();
  console.log("✅ Microcredit deployed to:", microcreditAddress);

  // Deploy CommunitySavings
  console.log("\nDeploying CommunitySavings contract...");
  const CommunitySavings = await ethers.getContractFactory("CommunitySavings");
  const communitySavings = await CommunitySavings.deploy(USDC_ADDRESS);
  await communitySavings.waitForDeployment();
  const communitySavingsAddress = await communitySavings.getAddress();
  console.log("✅ CommunitySavings deployed to:", communitySavingsAddress);

  // Guardar addresses
  const deploymentInfo = {
    network: "scrollSepolia",
    chainId: 534351,
    deployedAt: new Date().toISOString(),
    deployer: deployer.address,
    contracts: {
      WaterPayment: waterPaymentAddress,
      Microcredit: microcreditAddress,
      CommunitySavings: communitySavingsAddress,
    },
    tokens: {
      USDC: USDC_ADDRESS,
      DAI: DAI_ADDRESS,
    },
  };

  console.log("\n📋 Deployment Summary:");
  console.log(JSON.stringify(deploymentInfo, null, 2));

  // Verificar contratos (opcional, requiere API key)
  if (process.env.SCROLL_API_KEY) {
    console.log("\n⏳ Waiting for block confirmations...");
    await new Promise(resolve => setTimeout(resolve, 30000));

    try {
      console.log("Verifying WaterPayment...");
      await run("verify:verify", {
        address: waterPaymentAddress,
        constructorArguments: [USDC_ADDRESS, DAI_ADDRESS],
        network: "scrollSepolia",
      });

      console.log("Verifying Microcredit...");
      await run("verify:verify", {
        address: microcreditAddress,
        constructorArguments: [USDC_ADDRESS],
        network: "scrollSepolia",
      });

      console.log("Verifying CommunitySavings...");
      await run("verify:verify", {
        address: communitySavingsAddress,
        constructorArguments: [USDC_ADDRESS],
        network: "scrollSepolia",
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

