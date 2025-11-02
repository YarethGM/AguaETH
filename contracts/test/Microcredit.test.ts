import { expect } from "chai";
import { ethers } from "hardhat";
import { Microcredit } from "../typechain-types";
import { MockERC20 } from "../typechain-types";

describe("Microcredit", function () {
  let microcredit: Microcredit;
  let mockUSDC: MockERC20;
  let owner: any;
  let user1: any;

  beforeEach(async function () {
    [owner, user1] = await ethers.getSigners();

    const MockERC20Factory = await ethers.getContractFactory("MockERC20");
    mockUSDC = await MockERC20Factory.deploy("USDC Token", "USDC", 6);

    const MicrocreditFactory = await ethers.getContractFactory("Microcredit");
    microcredit = await MicrocreditFactory.deploy(await mockUSDC.getAddress());

    // Fund community fund
    const fundAmount = ethers.parseUnits("10000", 6);
    await mockUSDC.mint(await microcredit.getAddress(), fundAmount);
  });

  describe("Loan Application", function () {
    it("Should create loan application", async function () {
      const requestedAmount = ethers.parseUnits("500", 6);
      const duration = 90; // days

      await expect(
        microcredit.applyForLoan(0, requestedAmount, duration, "Emergency")
      ).to.emit(microcredit, "LoanApplicationCreated");
    });

    it("Should revert if amount too high", async function () {
      const requestedAmount = ethers.parseUnits("2000", 6);
      const duration = 90;

      await expect(
        microcredit.applyForLoan(0, requestedAmount, duration, "Emergency")
      ).to.be.revertedWith("Amount too high");
    });

    it("Should revert if duration invalid", async function () {
      const requestedAmount = ethers.parseUnits("500", 6);

      await expect(
        microcredit.applyForLoan(0, requestedAmount, 10, "Emergency")
      ).to.be.revertedWith("Invalid duration");
    });
  });

  describe("Loan Approval", function () {
    beforeEach(async function () {
      const requestedAmount = ethers.parseUnits("500", 6);
      await microcredit.applyForLoan(0, requestedAmount, 90, "Emergency");
    });

    it("Should approve loan", async function () {
      const interestRate = 300; // 3%
      await expect(
        microcredit.approveLoan(0, interestRate)
      ).to.emit(microcredit, "LoanApproved");
    });

    it("Should revert if not owner", async function () {
      await expect(
        microcredit.connect(user1).approveLoan(0, 300)
      ).to.be.revertedWithCustomError(microcredit, "OwnableUnauthorizedAccount");
    });
  });

  describe("Loan Payment", function () {
    beforeEach(async function () {
      const requestedAmount = ethers.parseUnits("500", 6);
      await microcredit.applyForLoan(0, requestedAmount, 90, "Emergency");
      await microcredit.approveLoan(0, 300);

      // Approve owner to receive funds
      await microcredit.transferOwnership(owner.address);
    });

    it("Should process loan payment", async function () {
      const paymentAmount = ethers.parseUnits("100", 6);
      await mockUSDC.mint(user1.address, paymentAmount);
      await mockUSDC.connect(user1).approve(await microcredit.getAddress(), paymentAmount);

      await expect(
        microcredit.connect(user1).makePayment(0, paymentAmount)
      ).to.emit(microcredit, "PaymentMade");
    });
  });
});

