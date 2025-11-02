import { expect } from "chai";
import { ethers } from "hardhat";
import { CommunitySavings } from "../typechain-types";
import { MockERC20 } from "../typechain-types";

describe("CommunitySavings", function () {
  let communitySavings: CommunitySavings;
  let mockUSDC: MockERC20;
  let owner: any;
  let user1: any;

  beforeEach(async function () {
    [owner, user1] = await ethers.getSigners();

    const MockERC20Factory = await ethers.getContractFactory("MockERC20");
    mockUSDC = await MockERC20Factory.deploy("USDC Token", "USDC", 6);

    const CommunitySavingsFactory = await ethers.getContractFactory("CommunitySavings");
    communitySavings = await CommunitySavingsFactory.deploy(await mockUSDC.getAddress());
  });

  describe("Account Creation", function () {
    it("Should create savings account", async function () {
      await expect(
        communitySavings.createSavingsAccount(0)
      ).to.emit(communitySavings, "SavingsAccountCreated");
    });

    it("Should revert if account exists", async function () {
      await communitySavings.createSavingsAccount(0);
      
      await expect(
        communitySavings.createSavingsAccount(0)
      ).to.be.revertedWith("Account exists");
    });
  });

  describe("Deposit", function () {
    beforeEach(async function () {
      await communitySavings.createSavingsAccount(0);
    });

    it("Should process deposit", async function () {
      const depositAmount = ethers.parseUnits("1000", 6);
      await mockUSDC.mint(user1.address, depositAmount);
      await mockUSDC.connect(user1).approve(await communitySavings.getAddress(), depositAmount);

      await expect(
        communitySavings.connect(user1).deposit(0, depositAmount)
      ).to.emit(communitySavings, "DepositMade");
    });

    it("Should revert if below minimum", async function () {
      const depositAmount = ethers.parseUnits("0.5", 6);
      await mockUSDC.mint(user1.address, depositAmount);
      await mockUSDC.connect(user1).approve(await communitySavings.getAddress(), depositAmount);

      await expect(
        communitySavings.connect(user1).deposit(0, depositAmount)
      ).to.be.revertedWith("Below minimum");
    });
  });

  describe("Withdraw", function () {
    beforeEach(async function () {
      await communitySavings.createSavingsAccount(0);
      
      const depositAmount = ethers.parseUnits("1000", 6);
      await mockUSDC.mint(user1.address, depositAmount);
      await mockUSDC.connect(user1).approve(await communitySavings.getAddress(), depositAmount);
      await communitySavings.connect(user1).deposit(0, depositAmount);
    });

    it("Should process withdrawal", async function () {
      const withdrawAmount = ethers.parseUnits("500", 6);

      await expect(
        communitySavings.connect(user1).withdraw(0, withdrawAmount)
      ).to.emit(communitySavings, "WithdrawalMade");
    });

    it("Should revert if insufficient balance", async function () {
      const withdrawAmount = ethers.parseUnits("2000", 6);

      await expect(
        communitySavings.connect(user1).withdraw(0, withdrawAmount)
      ).to.be.revertedWith("Insufficient balance");
    });
  });

  describe("Balance Queries", function () {
    beforeEach(async function () {
      await communitySavings.createSavingsAccount(0);
    });

    it("Should return correct balance", async function () {
      const balance = await communitySavings.getBalance(0);
      expect(balance).to.equal(0);
    });
  });
});

