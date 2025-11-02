// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/utils/structs/EnumerableSet.sol";
import "../shared/IWaterPayment.sol";

/**
 * @title ArbitrumWaterPayment
 * @dev Versión optimizada para Arbitrum con características adicionales
 * @notice Incluye: batch payments, gas optimization, multi-token support
 */
contract ArbitrumWaterPayment is IWaterPayment, Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;
    using EnumerableSet for EnumerableSet.AddressSet;

    mapping(uint256 => WaterConsumer) public consumers;
    mapping(uint256 => Payment) public payments;
    mapping(string => uint256) public ensToConsumerId;
    mapping(address => bool) public authorizedTokens;
    
    uint256 public nextConsumerId;
    uint256 public nextPaymentId;
    
    EnumerableSet.AddressSet private supportedTokens;
    
    // Configuración optimizada
    uint256 public baseMonthlyRate;
    uint256 public systemFeeBps = 50;
    
    // Límites batch
    uint256 public constant MAX_BATCH_SIZE = 100;

    modifier onlyValidConsumer(uint256 _consumerId) {
        require(_consumerId < nextConsumerId, "Invalid consumer ID");
        require(consumers[_consumerId].isActive, "Consumer not active");
        _;
    }

    event TokenAuthorized(address indexed token, bool authorized);
    event BatchPaymentCompleted(uint256[] consumerIds, uint256 totalAmount);

    constructor(
        address[] memory _initialTokens
    ) {
        baseMonthlyRate = 500 * 10**18;
        
        // Agregar tokens iniciales
        for (uint256 i = 0; i < _initialTokens.length; i++) {
            if (_initialTokens[i] != address(0)) {
                supportedTokens.add(_initialTokens[i]);
                authorizedTokens[_initialTokens[i]] = true;
            }
        }
    }

    /**
     * @dev Registrar consumidor
     */
    function registerConsumer(
        string calldata _ensName,
        address _wallet,
        uint256 _monthlyRate
    ) external onlyOwner returns (uint256 consumerId) {
        require(bytes(_ensName).length > 0, "ENS name required");
        require(_wallet != address(0), "Invalid wallet");
        require(ensToConsumerId[_ensName] == 0, "ENS already registered");
        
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
     * @dev Registrar múltiples consumidores (batch)
     */
    function registerConsumersBatch(
        string[] calldata _ensNames,
        address[] calldata _wallets,
        uint256[] calldata _monthlyRates
    ) external onlyOwner {
        require(
            _ensNames.length == _wallets.length && 
            _wallets.length == _monthlyRates.length,
            "Arrays length mismatch"
        );
        require(_ensNames.length <= MAX_BATCH_SIZE, "Batch too large");
        
        for (uint256 i = 0; i < _ensNames.length; i++) {
            require(bytes(_ensNames[i]).length > 0, "ENS name required");
            require(_wallets[i] != address(0), "Invalid wallet");
            require(ensToConsumerId[_ensNames[i]] == 0, "ENS already registered");
            
            uint256 consumerId = nextConsumerId++;
            
            consumers[consumerId] = WaterConsumer({
                ensName: _ensNames[i],
                wallet: _wallets[i],
                totalConsumption: 0,
                balance: 0,
                isActive: true,
                lastPaymentDate: block.timestamp,
                monthlyRate: _monthlyRates[i] > 0 ? _monthlyRates[i] : baseMonthlyRate
            });
            
            ensToConsumerId[_ensNames[i]] = consumerId;
            
            emit ConsumerRegistered(consumerId, _ensNames[i], _wallets[i]);
        }
    }

    /**
     * @dev Pago con token ERC20 genérico
     */
    function makePaymentToken(
        uint256 _consumerId,
        address _token,
        uint256 _amount,
        string calldata _ipfsHash
    ) external onlyValidConsumer(_consumerId) nonReentrant {
        require(authorizedTokens[_token], "Token not authorized");
        require(_amount > 0, "Amount required");
        require(bytes(_ipfsHash).length > 0, "IPFS hash required");

        WaterConsumer storage consumer = consumers[_consumerId];
        
        uint256 systemFee = (_amount * systemFeeBps) / 10000;
        uint256 paymentAmount = _amount - systemFee;
        
        IERC20(_token).safeTransferFrom(msg.sender, address(this), _amount);
        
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
     * @dev Pago batch para múltiples consumidores
     */
    function makeBatchPayment(
        uint256[] calldata _consumerIds,
        address _token,
        uint256[] calldata _amounts,
        string[] calldata _ipfsHashes
    ) external nonReentrant {
        require(authorizedTokens[_token], "Token not authorized");
        require(
            _consumerIds.length == _amounts.length && 
            _amounts.length == _ipfsHashes.length,
            "Arrays length mismatch"
        );
        require(_consumerIds.length <= MAX_BATCH_SIZE, "Batch too large");
        
        uint256 totalAmount = 0;
        
        for (uint256 i = 0; i < _consumerIds.length; i++) {
            require(consumers[_consumerIds[i]].isActive, "Consumer not active");
            totalAmount += _amounts[i];
        }
        
        // Transferir total
        IERC20(_token).safeTransferFrom(msg.sender, address(this), totalAmount);
        
        // Procesar pagos
        for (uint256 i = 0; i < _consumerIds.length; i++) {
            WaterConsumer storage consumer = consumers[_consumerIds[i]];
            uint256 systemFee = (_amounts[i] * systemFeeBps) / 10000;
            uint256 paymentAmount = _amounts[i] - systemFee;
            
            consumer.balance += paymentAmount;
            consumer.lastPaymentDate = block.timestamp;
            
            uint256 paymentId = nextPaymentId++;
            payments[paymentId] = Payment({
                consumerId: _consumerIds[i],
                amount: paymentAmount,
                timestamp: block.timestamp,
                ipfsHash: _ipfsHashes[i],
                isCompleted: true
            });
            
            emit PaymentReceived(_consumerIds[i], paymentId, paymentAmount, _ipfsHashes[i]);
        }
        
        emit BatchPaymentCompleted(_consumerIds, totalAmount);
    }

    /**
     * @dev Pago en ETH/native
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
     * @dev Actualizar consumo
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
     * @dev Retirar balance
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
     * @dev Autorizar/desautorizar token
     */
    function setAuthorizedToken(
        address _token,
        bool _authorized
    ) external onlyOwner {
        if (_authorized) {
            supportedTokens.add(_token);
        } else {
            supportedTokens.remove(_token);
        }
        authorizedTokens[_token] = _authorized;
        
        emit TokenAuthorized(_token, _authorized);
    }

    /**
     * @dev Obtener lista de tokens soportados
     */
    function getSupportedTokens() external view returns (address[] memory) {
        return supportedTokens.values();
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
        require(_newFeeBps <= 1000, "Fee too high");
        systemFeeBps = _newFeeBps;
    }

    function setBaseMonthlyRate(uint256 _newRate) external onlyOwner {
        require(_newRate > 0, "Invalid rate");
        baseMonthlyRate = _newRate;
    }

    function withdrawFees() external onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No fees to withdraw");
        
        (bool success, ) = owner().call{value: balance}("");
        require(success, "Transfer failed");
    }
}

