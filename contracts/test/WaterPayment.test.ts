import { expect } from "chai";
import { ethers } from "hardhat";
import { WaterPayment } from "../typechain-types";
import { MockERC20 } from "../typechain-types";

describe("WaterPayment", function () {
  let waterPayment: WaterPayment;
  let mockUSDC: MockERC20;
  let mockDAI: MockERC20;
  let owner: any;
  let user1: any;
  let user2: any;

  beforeEach(async function () {
    [owner, user1, user2] = await ethers.getSigners();

    // Deploy Mock Tokens
    const MockERC20Factory = await ethers.getContractFactory("MockERC20");
    mockUSDC = await MockERC20Factory.deploy("USDC Token", "USDC", 6);
    mockDAI = await MockERC20Factory.deploy("DAI Token", "DAI", 18);

    // Deploy WaterPayment
    const WaterPaymentFactory = await ethers.getContractFactory("WaterPayment");
    waterPayment = await WaterPaymentFactory.deploy(
      await mockUSDC.getAddress(),
      await mockDAI.getAddress()
    );

    // Transfer ownership to owner
    await waterPayment.transferOwnership(owner.address);
  });

  describe("Deployment", function () {
    it("Should set the correct tokens", async function () {
      expect(await waterPayment.usdcToken()).to.equal(await mockUSDC.getAddress());
      expect(await waterPayment.daiToken()).to.equal(await mockDAI.getAddress());
    });

    it("Should set the correct base monthly rate", async function () {
      expect(await waterPayment.baseMonthlyRate()).to.equal(ethers.parseEther("500"));
    });
  });

  describe("Consumer Registration", function () {
    it("Should register a new consumer", async function () {
      const tx = await waterPayment.registerConsumer(
        "casa123.aguapay.eth",
        user1.address,
        ethers.parseEther("500")
      );

      const receipt = await tx.wait();
      const event = receipt?.logs.find(log => {
        try {
          const parsed = waterPayment.interface.parseLog(log);
          return parsed?.name === "ConsumerRegistered";
        } catch {
          return false;
        }
      });

      expect(event).to.not.be.undefined;

      const consumer = await waterPayment.getConsumer(0);
      expect(consumer.ensName).to.equal("casa123.aguapay.eth");
      expect(consumer.wallet).to.equal(user1.address);
      expect(consumer.isActive).to.be.true;
    });

    it("Should revert if ENS name is empty", async function () {
      await expect(
        waterPayment.registerConsumer("", user1.address, ethers.parseEther("500"))
      ).to.be.revertedWith("ENS name required");
    });

    it("Should revert if wallet is zero address", async function () {
      await expect(
        waterPayment.registerConsumer("test.eth", ethers.ZeroAddress, ethers.parseEther("500"))
      ).to.be.revertedWith("Invalid wallet");
    });

    it("Should revert if not owner", async function () {
      await expect(
        waterPayment.connect(user1).registerConsumer("test.eth", user1.address, ethers.parseEther("500"))
      ).to.be.revertedWithCustomError(waterPayment, "OwnableUnauthorizedAccount");
    });
  });

  describe("Payment Processing", function () {
    beforeEach(async function () {
      await waterPayment.registerConsumer("casa123.aguapay.eth", user1.address, ethers.parseEther("500"));
    });

    it("Should process USDC payment", async function () {
      const paymentAmount = ethers.parseUnits("100", 6); // USDC has 6 decimals
      const ipfsHash = "QmTestHash12345";

      // Mint USDC to user1
      await mockUSDC.mint(user1.address, paymentAmount);
      
      // Approve and make payment
      await mockUSDC.connect(user1).approve(await waterPayment.getAddress(), paymentAmount);
      await waterPayment.connect(user1).makePaymentUSDC(0, paymentAmount, ipfsHash);

      const consumer = await waterPayment.getConsumer(0);
      expect(consumer.balance).to.be.gt(0);
    });

    it("Should process DAI payment", async function () {
      const paymentAmount = ethers.parseEther("100");
      const ipfsHash = "QmTestHash12345";

      await mockDAI.mint(user1.address, paymentAmount);
      await mockDAI.connect(user1).approve(await waterPayment.getAddress(), paymentAmount);
      await waterPayment.connect(user1).makePaymentDAI(0, paymentAmount, ipfsHash);

      const consumer = await waterPayment.getConsumer(0);
      expect(consumer.balance).to.be.gt(0);
    });

    it("Should emit PaymentReceived event", async function () {
      const paymentAmount = ethers.parseUnits("100", 6);
      const ipfsHash = "QmTestHash12345";

      await mockUSDC.mint(user1.address, paymentAmount);
      await mockUSDC.connect(user1).approve(await waterPayment.getAddress(), paymentAmount);
      
      await expect(
        waterPayment.connect(user1).makePaymentUSDC(0, paymentAmount, ipfsHash)
      ).to.emit(waterPayment, "PaymentReceived");
    });
  });

  describe("Consumption Updates", function () {
    beforeEach(async function () {
      await waterPayment.registerConsumer("casa123.aguapay.eth", user1.address, ethers.parseEther("500"));
    });

    it("Should update consumption", async function () {
      const consumption = 25; // m³
      await waterPayment.updateConsumption(0, consumption);

      const consumer = await waterPayment.getConsumer(0);
      expect(consumer.totalConsumption).to.equal(consumption);
    });

    it("Should emit ConsumptionUpdated event", async function () {
      const consumption = 25;
      await expect(
        waterPayment.updateConsumption(0, consumption)
      ).to.emit(waterPayment, "ConsumptionUpdated");
    });
  });

  describe("Configuration", function () {
    it("Should allow owner to set system fee", async function () {
      const newFee = 100; // 1%
      await waterPayment.setSystemFeeBps(newFee);
      expect(await waterPayment.systemFeeBps()).to.equal(newFee);
    });

    it("Should revert if fee exceeds maximum", async function () {
      await expect(waterPayment.setSystemFeeBps(2000)).to.be.revertedWith("Fee too high");
    });
  });
});

