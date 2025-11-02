import { ethers } from "hardhat";
import * as dotenv from "dotenv";

dotenv.config();

async function main() {
  console.log("🚀 Deploying AquaPay contracts to Hardhat Network...\n");

  const [deployer] = await ethers.getSigners();
  console.log("Deploying with account:", deployer.address);
  
  const balance = await ethers.provider.getBalance(deployer.address);
  console.log("Account balance:", ethers.formatEther(balance), "ETH\n");

  // Primero desplegar mocks de tokens ERC20
  console.log("Deploying Mock ERC20 tokens...");
  const MockERC20 = await ethers.getContractFactory("MockERC20");
  
  const mockUSDC = await MockERC20.deploy("USDC Token", "USDC", 6);
  await mockUSDC.waitForDeployment();
  const usdcAddress = await mockUSDC.getAddress();
  console.log("✅ Mock USDC deployed to:", usdcAddress);

  const mockDAI = await MockERC20.deploy("DAI Token", "DAI", 18);
  await mockDAI.waitForDeployment();
  const daiAddress = await mockDAI.getAddress();
  console.log("✅ Mock DAI deployed to:", daiAddress);

  // Deploy WaterPayment
  console.log("\nDeploying WaterPayment contract...");
  const WaterPayment = await ethers.getContractFactory("WaterPayment");
  const waterPayment = await WaterPayment.deploy(usdcAddress, daiAddress);
  await waterPayment.waitForDeployment();
  const waterPaymentAddress = await waterPayment.getAddress();
  console.log("✅ WaterPayment deployed to:", waterPaymentAddress);

  // Deploy Microcredit
  console.log("\nDeploying Microcredit contract...");
  const Microcredit = await ethers.getContractFactory("Microcredit");
  const microcredit = await Microcredit.deploy(usdcAddress);
  await microcredit.waitForDeployment();
  const microcreditAddress = await microcredit.getAddress();
  console.log("✅ Microcredit deployed to:", microcreditAddress);

  // Deploy CommunitySavings
  console.log("\nDeploying CommunitySavings contract...");
  const CommunitySavings = await ethers.getContractFactory("CommunitySavings");
  const communitySavings = await CommunitySavings.deploy(usdcAddress);
  await communitySavings.waitForDeployment();
  const communitySavingsAddress = await communitySavings.getAddress();
  console.log("✅ CommunitySavings deployed to:", communitySavingsAddress);

  // Deploy ArbitrumWaterPayment
  console.log("\nDeploying ArbitrumWaterPayment contract...");
  const ArbitrumWaterPayment = await ethers.getContractFactory("ArbitrumWaterPayment");
  const arbitrumWaterPayment = await ArbitrumWaterPayment.deploy([usdcAddress]);
  await arbitrumWaterPayment.waitForDeployment();
  const arbitrumWaterPaymentAddress = await arbitrumWaterPayment.getAddress();
  console.log("✅ ArbitrumWaterPayment deployed to:", arbitrumWaterPaymentAddress);

  // Guardar addresses
  const deploymentInfo = {
    network: "hardhat",
    chainId: 31337,
    deployedAt: new Date().toISOString(),
    deployer: deployer.address,
    tokens: {
      USDC: usdcAddress,
      DAI: daiAddress,
    },
    contracts: {
      WaterPayment: waterPaymentAddress,
      Microcredit: microcreditAddress,
      CommunitySavings: communitySavingsAddress,
      ArbitrumWaterPayment: arbitrumWaterPaymentAddress,
    },
  };

  console.log("\n📋 Deployment Summary:");
  console.log(JSON.stringify(deploymentInfo, null, 2));

  console.log("\n✅ All contracts deployed successfully!");
  console.log("\n💡 Note: These are deployed to Hardhat's in-memory network.");
  console.log("   For persistent deployment, configure testnet in .env");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
