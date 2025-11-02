// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

/**
 * @title Microcredit
 * @dev Sistema de microcréditos para usuarios de agua
 * @notice Permite préstamos pequeños con intereses competitivos
 */
contract Microcredit is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    struct Loan {
        
        uint256 loanId;
        uint256 consumerId;
        uint256 principal;
        uint256 interestRate;     // en bps (100 = 1%)
        uint256 duration;          // días
        uint256 borrowedAt;
        uint256 dueDate;
        uint256 amountPaid;
        bool isActive;
        bool isDefaulted;
    }

    struct LoanApplication {
        uint256 consumerId;
        uint256 requestedAmount;
        uint256 duration;
        string reason;
        uint256 timestamp;
    }

    mapping(uint256 => Loan) public loans;
    mapping(uint256 => uint256[]) public consumerLoans; // consumerId => loanIds[]
    mapping(uint256 => LoanApplication) public loanApplications;
    
    uint256 public nextLoanId;
    uint256 public nextApplicationId;

    IERC20 public immutable stablecoin;
    
    uint256 public maxLoanAmount = 1000 * 10**18; // 1000 USDC max
    uint256 public minLoanAmount = 10 * 10**18;   // 10 USDC min
    uint256 public baseInterestRate = 300;        // 3% anual
    uint256 public defaultPenaltyRate = 500;      // 5% adicional por default
    
    // Fondo comunitario mínimo
    uint256 public communityFundBalance;
    uint256 public minFundBalance = 10000 * 10**18; // 10,000 USDC min
    
    event LoanApplicationCreated(
        uint256 indexed applicationId,
        uint256 indexed consumerId,
        uint256 requestedAmount
    );
    
    event LoanApproved(
        uint256 indexed loanId,
        uint256 indexed consumerId,
        uint256 principal,
        uint256 interestRate
    );
    
    event PaymentMade(
        uint256 indexed loanId,
        uint256 amount,
        uint256 remainingBalance
    );
    
    event LoanDefaulted(
        uint256 indexed loanId,
        uint256 indexed consumerId
    );
    
    event LoanCompleted(
        uint256 indexed loanId,
        uint256 indexed consumerId
    );

    constructor(
        address _stablecoin
    ) {
        require(_stablecoin != address(0), "Invalid token address");
        stablecoin = IERC20(_stablecoin);
    }

    /**
     * @dev Solicitar microcrédito
     */
    function applyForLoan(
        uint256 _consumerId,
        uint256 _requestedAmount,
        uint256 _duration,
        string calldata _reason
    ) external returns (uint256 applicationId) {
        require(_requestedAmount >= minLoanAmount, "Amount too low");
        require(_requestedAmount <= maxLoanAmount, "Amount too high");
        require(_duration >= 30 && _duration <= 365, "Invalid duration");
        require(communityFundBalance >= _requestedAmount, "Insufficient fund");

        applicationId = nextApplicationId++;
        
        loanApplications[applicationId] = LoanApplication({
            consumerId: _consumerId,
            requestedAmount: _requestedAmount,
            duration: _duration,
            reason: _reason,
            timestamp: block.timestamp
        });

        emit LoanApplicationCreated(applicationId, _consumerId, _requestedAmount);
    }

    /**
     * @dev Aprobar préstamo (solo owner)
     */
    function approveLoan(
        uint256 _applicationId,
        uint256 _interestRate
    ) external onlyOwner {
        LoanApplication memory application = loanApplications[_applicationId];
        require(bytes(application.reason).length > 0, "Application not found");
        
        uint256 loanId = nextLoanId++;
        uint256 dueDate = block.timestamp + (application.duration * 1 days);
        
        loans[loanId] = Loan({
            loanId: loanId,
            consumerId: application.consumerId,
            principal: application.requestedAmount,
            interestRate: _interestRate > 0 ? _interestRate : baseInterestRate,
            duration: application.duration,
            borrowedAt: block.timestamp,
            dueDate: dueDate,
            amountPaid: 0,
            isActive: true,
            isDefaulted: false
        });
        
        consumerLoans[application.consumerId].push(loanId);
        
        // Descontar del fondo
        communityFundBalance -= application.requestedAmount;
        
        // Transferir stablecoin al solicitante
        stablecoin.safeTransfer(msg.sender, application.requestedAmount);
        
        // Borrar aplicación
        delete loanApplications[_applicationId];
        
        emit LoanApproved(loanId, application.consumerId, application.requestedAmount, loans[loanId].interestRate);
    }

    /**
     * @dev Realizar pago del préstamo
     */
    function makePayment(
        uint256 _loanId,
        uint256 _amount
    ) external nonReentrant {
        Loan storage loan = loans[_loanId];
        require(loan.isActive, "Loan not active");
        require(!loan.isDefaulted, "Loan defaulted");
        
        uint256 totalOwed = calculateTotalOwed(_loanId);
        require(_amount <= totalOwed - loan.amountPaid, "Overpayment");
        
        loan.amountPaid += _amount;
        
        stablecoin.safeTransferFrom(msg.sender, address(this), _amount);
        
        // Si está completo
        if (loan.amountPaid >= totalOwed) {
            loan.isActive = false;
            emit LoanCompleted(_loanId, loan.consumerId);
        }
        
        emit PaymentMade(_loanId, _amount, totalOwed - loan.amountPaid);
    }

    /**
     * @dev Marcar préstamo como default (solo owner)
     */
    function markAsDefault(uint256 _loanId) external onlyOwner {
        Loan storage loan = loans[_loanId];
        require(loan.isActive, "Loan not active");
        require(block.timestamp > loan.dueDate, "Not overdue");
        
        loan.isDefaulted = true;
        
        emit LoanDefaulted(_loanId, loan.consumerId);
    }

    /**
     * @dev Calcular monto total adeudado
     */
    function calculateTotalOwed(uint256 _loanId) public view returns (uint256) {
        Loan memory loan = loans[_loanId];
        if (!loan.isActive) return 0;
        
        // Interés simple anual
        uint256 interest = (loan.principal * loan.interestRate * loan.duration) / (10000 * 365);
        
        // Penalty por default
        if (loan.isDefaulted) {
            uint256 penalty = (loan.principal * defaultPenaltyRate) / 10000;
            return loan.principal + interest + penalty;
        }
        
        return loan.principal + interest;
    }

    /**
     * @dev Contribuir al fondo comunitario
     */
    function contributeToFund(uint256 _amount) external nonReentrant {
        require(_amount > 0, "Amount required");
        
        stablecoin.safeTransferFrom(msg.sender, address(this), _amount);
        communityFundBalance += _amount;
    }

    /**
     * @dev Obtener préstamos de un consumidor
     */
    function getConsumerLoans(uint256 _consumerId) external view returns (uint256[] memory) {
        return consumerLoans[_consumerId];
    }

    /**
     * @dev Obtener detalles de un préstamo
     */
    function getLoan(uint256 _loanId) external view returns (Loan memory) {
        return loans[_loanId];
    }

    // Configuración
    function setMaxLoanAmount(uint256 _amount) external onlyOwner {
        require(_amount > minLoanAmount, "Max must be > min");
        maxLoanAmount = _amount;
    }

    function setMinLoanAmount(uint256 _amount) external onlyOwner {
        require(_amount > 0, "Invalid amount");
        minLoanAmount = _amount;
    }

    function setBaseInterestRate(uint256 _rateBps) external onlyOwner {
        require(_rateBps <= 1000, "Rate too high"); // Max 10%
        baseInterestRate = _rateBps;
    }

    function setMinFundBalance(uint256 _amount) external onlyOwner {
        minFundBalance = _amount;
    }

    function withdrawExcessFunds() external onlyOwner {
        require(communityFundBalance > minFundBalance, "Below minimum");
        uint256 excess = communityFundBalance - minFundBalance;
        communityFundBalance -= excess;
        stablecoin.safeTransfer(owner(), excess);
    }
}

