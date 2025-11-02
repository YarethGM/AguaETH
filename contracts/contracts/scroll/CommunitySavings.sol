// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

/**
 * @title CommunitySavings
 * @dev Sistema de ahorro comunitario con interés
 * @notice Permite a los usuarios ahorrar y ganar intereses
 */
contract CommunitySavings is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    struct SavingsAccount {
        uint256 consumerId;
        uint256 balance;
        uint256 lastInterestCalculation;
        bool isActive;
        uint256 totalInterestEarned;
    }

    mapping(uint256 => SavingsAccount) public savingsAccounts;
    mapping(uint256 => uint256[]) public deposits; // consumerId => timestamps
    
    IERC20 public immutable stablecoin;
    
    uint256 public interestRateBps = 200;  // 2% anual
    uint256 public minDeposit = 1 * 10**18; // 1 USDC mín
    uint256 public compoundFrequency = 30 days; // Interés compuesto mensual
    
    uint256 public totalDeposits;
    uint256 public totalInterestPaid;

    event SavingsAccountCreated(uint256 indexed consumerId);
    event DepositMade(
        uint256 indexed consumerId,
        uint256 amount,
        uint256 newBalance
    );
    event WithdrawalMade(
        uint256 indexed consumerId,
        uint256 amount,
        uint256 remainingBalance
    );
    event InterestAccrued(
        uint256 indexed consumerId,
        uint256 interest,
        uint256 newBalance
    );

    constructor(
        address _stablecoin
    ) {
        require(_stablecoin != address(0), "Invalid token address");
        stablecoin = IERC20(_stablecoin);
    }

    /**
     * @dev Crear cuenta de ahorros
     */
    function createSavingsAccount(uint256 _consumerId) external {
        require(!savingsAccounts[_consumerId].isActive, "Account exists");
        
        savingsAccounts[_consumerId] = SavingsAccount({
            consumerId: _consumerId,
            balance: 0,
            lastInterestCalculation: block.timestamp,
            isActive: true,
            totalInterestEarned: 0
        });
        
        emit SavingsAccountCreated(_consumerId);
    }

    /**
     * @dev Depositar en cuenta de ahorros
     */
    function deposit(
        uint256 _consumerId,
        uint256 _amount
    ) external nonReentrant {
        require(savingsAccounts[_consumerId].isActive, "Account not active");
        require(_amount >= minDeposit, "Below minimum");
        
        SavingsAccount storage account = savingsAccounts[_consumerId];
        
        // Calcular y actualizar interés acumulado
        _accrueInterest(_consumerId);
        
        // Transferir tokens
        stablecoin.safeTransferFrom(msg.sender, address(this), _amount);
        
        account.balance += _amount;
        totalDeposits += _amount;
        deposits[_consumerId].push(block.timestamp);
        
        emit DepositMade(_consumerId, _amount, account.balance);
    }

    /**
     * @dev Retirar de cuenta de ahorros
     */
    function withdraw(
        uint256 _consumerId,
        uint256 _amount
    ) external nonReentrant {
        SavingsAccount storage account = savingsAccounts[_consumerId];
        require(account.isActive, "Account not active");
        
        // Calcular interés primero
        _accrueInterest(_consumerId);
        
        require(account.balance >= _amount, "Insufficient balance");
        
        account.balance -= _amount;
        totalDeposits -= _amount;
        
        stablecoin.safeTransfer(msg.sender, _amount);
        
        emit WithdrawalMade(_consumerId, _amount, account.balance);
    }

    /**
     * @dev Calcular interés acumulado
     */
    function _accrueInterest(uint256 _consumerId) internal {
        SavingsAccount storage account = savingsAccounts[_consumerId];
        
        uint256 timeSinceLastCalculation = block.timestamp - account.lastInterestCalculation;
        
        if (timeSinceLastCalculation >= compoundFrequency && account.balance > 0) {
            // Interés compuesto mensual
            uint256 periods = timeSinceLastCalculation / compoundFrequency;
            
            // (1 + r/n)^nt donde r=annual rate, n=compounds per year, t=periods
            // Simplificado para interés simple mensual
            uint256 interest = (account.balance * interestRateBps * periods) / (10000 * 12);
            
            account.balance += interest;
            account.totalInterestEarned += interest;
            totalInterestPaid += interest;
            account.lastInterestCalculation += (periods * compoundFrequency);
            
            emit InterestAccrued(_consumerId, interest, account.balance);
        }
    }

    /**
     * @dev Ver balance con interés calculado
     */
    function getBalance(uint256 _consumerId) external view returns (uint256) {
        SavingsAccount memory account = savingsAccounts[_consumerId];
        if (!account.isActive) return 0;
        
        uint256 timeSinceLastCalculation = block.timestamp - account.lastInterestCalculation;
        
        if (timeSinceLastCalculation >= compoundFrequency && account.balance > 0) {
            uint256 periods = timeSinceLastCalculation / compoundFrequency;
            uint256 interest = (account.balance * interestRateBps * periods) / (10000 * 12);
            return account.balance + interest;
        }
        
        return account.balance;
    }

    /**
     * @dev Calcular interés acumulado (view)
     */
    function getAccruedInterest(uint256 _consumerId) external view returns (uint256) {
        SavingsAccount memory account = savingsAccounts[_consumerId];
        if (!account.isActive || account.balance == 0) return 0;
        
        uint256 timeSinceLastCalculation = block.timestamp - account.lastInterestCalculation;
        
        if (timeSinceLastCalculation >= compoundFrequency) {
            uint256 periods = timeSinceLastCalculation / compoundFrequency;
            return (account.balance * interestRateBps * periods) / (10000 * 12);
        }
        
        return 0;
    }

    /**
     * @dev Obtener historial de depósitos
     */
    function getDepositHistory(uint256 _consumerId) external view returns (uint256[] memory) {
        return deposits[_consumerId];
    }

    // Configuración
    function setInterestRate(uint256 _rateBps) external onlyOwner {
        require(_rateBps <= 1000, "Rate too high");
        interestRateBps = _rateBps;
    }

    function setMinDeposit(uint256 _amount) external onlyOwner {
        minDeposit = _amount;
    }

    function setCompoundFrequency(uint256 _days) external onlyOwner {
        require(_days > 0 && _days <= 365, "Invalid duration");
        compoundFrequency = _days * 1 days;
    }

    /**
     * @dev Emergencia: retirar todos los fondos
     */
    function emergencyWithdraw() external onlyOwner {
        uint256 balance = stablecoin.balanceOf(address(this));
        require(balance > 0, "No balance");
        stablecoin.safeTransfer(owner(), balance);
    }
}

