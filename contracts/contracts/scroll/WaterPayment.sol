// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "../shared/IWaterPayment.sol";

/**
 * @title WaterPayment
 * @dev Main water payment system on Scroll zkEVM
 * @notice Manages water consumption tracking, payments, and billing
 */
contract WaterPayment is IWaterPayment, Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    mapping(uint256 => WaterConsumer) public consumers;
    mapping(uint256 => Payment) public payments;
    mapping(string => uint256) public ensToConsumerId;
    
    uint256 public nextConsumerId;
    uint256 public nextPaymentId;
    
    // Stablecoin addresses en Scroll
    IERC20 public immutable usdcToken;
    IERC20 public immutable daiToken;
    
    // Tarifa base mensual (en wei)
    uint256 public baseMonthlyRate;
    
    // Comisión del sistema (en bps, 100 = 1%)
    uint256 public systemFeeBps = 50; // 0.5%
    
    modifier onlyValidConsumer(uint256 _consumerId) {
        require(_consumerId < nextConsumerId, "Invalid consumer ID");
        require(consumers[_consumerId].isActive, "Consumer not active");
        _;
    }

    constructor(
        address _usdcToken,
        address _daiToken
    ) {
        require(_usdcToken != address(0), "Invalid USDC address");
        require(_daiToken != address(0), "Invalid DAI address");
        
        usdcToken = IERC20(_usdcToken);
        daiToken = IERC20(_daiToken);
        
        baseMonthlyRate = 500 * 10**18; // 500 USDC/DAI por defecto
    }

    /**
     * @dev Registrar nuevo consumidor de agua
     * @param _ensName Nombre ENS (ej: "casa123.aguapay.eth")
     * @param _wallet Dirección wallet del consumidor
     * @param _monthlyRate Tarifa mensual personalizada
     */
    function registerConsumer(
        string calldata _ensName,
        address _wallet,
        uint256 _monthlyRate
    ) external onlyOwner returns (uint256 consumerId) {
        require(bytes(_ensName).length > 0, "ENS name required");
        require(_wallet != address(0), "Invalid wallet");
        require(ensToConsumerId[_ensName] == 0, "ENS already registered");
        require(keccak256(bytes(consumers[ensToConsumerId[_ensName]].ensName)) != keccak256(bytes(_ensName)), "ENS taken");

        consumerId = nextConsumerId++;
        
        consumers[consumerId] = WaterConsumer({
            ensName: _ensName,
            wallet: _wallet,
            totalConsumption: 0,
            balance: 0,
            isActive: true,
            lastPaymentDate: block.timestamp,
            monthlyRate: _monthlyRate > 0 ? _monthlyRate : baseMonthlyRate
        });
        
        ensToConsumerId[_ensName] = consumerId;
        
        emit ConsumerRegistered(consumerId, _ensName, _wallet);
    }

    /**
     * @dev Realizar pago en ETH/native token
     * @param _consumerId ID del consumidor
     * @param _ipfsHash Hash IPFS del comprobante
     */
    function makePayment(
        uint256 _consumerId,
        string calldata _ipfsHash
    ) external payable onlyValidConsumer(_consumerId) nonReentrant {
        require(msg.value > 0, "Payment required");
        require(bytes(_ipfsHash).length > 0, "IPFS hash required");

        WaterConsumer storage consumer = consumers[_consumerId];
        
        uint256 systemFee = (msg.value * systemFeeBps) / 10000;
        uint256 paymentAmount = msg.value - systemFee;
        
        consumer.balance += paymentAmount;
        consumer.lastPaymentDate = block.timestamp;
        
        uint256 paymentId = nextPaymentId++;
        payments[paymentId] = Payment({
            consumerId: _consumerId,
            amount: paymentAmount,
            timestamp: block.timestamp,
            ipfsHash: _ipfsHash,
            isCompleted: true
        });
        
        emit PaymentReceived(_consumerId, paymentId, paymentAmount, _ipfsHash);
    }

    /**
     * @dev Pago con stablecoin USDC
     */
    function makePaymentUSDC(
        uint256 _consumerId,
        uint256 _amount,
        string calldata _ipfsHash
    ) external onlyValidConsumer(_consumerId) nonReentrant {
        require(_amount > 0, "Amount required");
        require(bytes(_ipfsHash).length > 0, "IPFS hash required");

        WaterConsumer storage consumer = consumers[_consumerId];
        
        uint256 systemFee = (_amount * systemFeeBps) / 10000;
        uint256 paymentAmount = _amount - systemFee;
        
        usdcToken.safeTransferFrom(msg.sender, address(this), _amount);
        
        consumer.balance += paymentAmount;
        consumer.lastPaymentDate = block.timestamp;
        
        uint256 paymentId = nextPaymentId++;
        payments[paymentId] = Payment({
            consumerId: _consumerId,
            amount: paymentAmount,
            timestamp: block.timestamp,
            ipfsHash: _ipfsHash,
            isCompleted: true
        });
        
        emit PaymentReceived(_consumerId, paymentId, paymentAmount, _ipfsHash);
    }

    /**
     * @dev Pago con stablecoin DAI
     */
    function makePaymentDAI(
        uint256 _consumerId,
        uint256 _amount,
        string calldata _ipfsHash
    ) external onlyValidConsumer(_consumerId) nonReentrant {
        require(_amount > 0, "Amount required");
        require(bytes(_ipfsHash).length > 0, "IPFS hash required");

        WaterConsumer storage consumer = consumers[_consumerId];
        
        uint256 systemFee = (_amount * systemFeeBps) / 10000;
        uint256 paymentAmount = _amount - systemFee;
        
        daiToken.safeTransferFrom(msg.sender, address(this), _amount);
        
        consumer.balance += paymentAmount;
        consumer.lastPaymentDate = block.timestamp;
        
        uint256 paymentId = nextPaymentId++;
        payments[paymentId] = Payment({
            consumerId: _consumerId,
            amount: paymentAmount,
            timestamp: block.timestamp,
            ipfsHash: _ipfsHash,
            isCompleted: true
        });
        
        emit PaymentReceived(_consumerId, paymentId, paymentAmount, _ipfsHash);
    }

    /**
     * @dev Actualizar consumo de agua
     */
    function updateConsumption(
        uint256 _consumerId,
        uint256 _consumption
    ) external onlyOwner onlyValidConsumer(_consumerId) {
        WaterConsumer storage consumer = consumers[_consumerId];
        consumer.totalConsumption += _consumption;
        
        emit ConsumptionUpdated(_consumerId, consumer.totalConsumption);
    }

    /**
     * @dev Retirar balance acumulado (solo owner)
     */
    function withdrawBalance(
        uint256 _consumerId,
        uint256 _amount
    ) external onlyOwner onlyValidConsumer(_consumerId) {
        WaterConsumer storage consumer = consumers[_consumerId];
        require(consumer.balance >= _amount, "Insufficient balance");
        
        consumer.balance -= _amount;
        
        (bool success, ) = owner().call{value: _amount}("");
        require(success, "Transfer failed");
        
        emit BalanceWithdrawn(_consumerId, _amount, owner());
    }

    /**
     * @dev Retirar fees acumulados
     */
    function withdrawFees() external onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No fees to withdraw");
        
        (bool success, ) = owner().call{value: balance}("");
        require(success, "Transfer failed");
    }

    // View functions
    function getConsumer(
        uint256 _consumerId
    ) external view override returns (WaterConsumer memory) {
        require(_consumerId < nextConsumerId, "Invalid consumer ID");
        return consumers[_consumerId];
    }

    function getPayment(
        uint256 _paymentId
    ) external view override returns (Payment memory) {
        require(_paymentId < nextPaymentId, "Invalid payment ID");
        return payments[_paymentId];
    }

    function getConsumerByENS(
        string calldata _ensName
    ) external view override returns (uint256) {
        return ensToConsumerId[_ensName];
    }

    function setSystemFeeBps(uint256 _newFeeBps) external onlyOwner {
        require(_newFeeBps <= 1000, "Fee too high"); // Max 10%
        systemFeeBps = _newFeeBps;
    }

    function setBaseMonthlyRate(uint256 _newRate) external onlyOwner {
        require(_newRate > 0, "Invalid rate");
        baseMonthlyRate = _newRate;
    }
}

