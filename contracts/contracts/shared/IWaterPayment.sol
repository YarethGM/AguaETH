// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title IWaterPayment
 * @dev Interface for water payment system
 */
interface IWaterPayment {
    struct WaterConsumer {
        string ensName;              // ej: "casa123.aguapay.eth"
        address wallet;
        uint256 totalConsumption;    // m³ consumidos
        uint256 balance;             // saldo disponible
        bool isActive;
        uint256 lastPaymentDate;
        uint256 monthlyRate;         // tarifa mensual
    }

    struct Payment {
        uint256 consumerId;
        uint256 amount;
        uint256 timestamp;
        string ipfsHash;            // comprobante IPFS
        bool isCompleted;
    }

    event ConsumerRegistered(
        uint256 indexed consumerId,
        string ensName,
        address indexed wallet
    );

    event PaymentReceived(
        uint256 indexed consumerId,
        uint256 indexed paymentId,
        uint256 amount,
        string ipfsHash
    );

    event ConsumptionUpdated(
        uint256 indexed consumerId,
        uint256 consumption
    );

    event BalanceWithdrawn(
        uint256 indexed consumerId,
        uint256 amount,
        address to
    );

    function registerConsumer(
        string calldata _ensName,
        address _wallet,
        uint256 _monthlyRate
    ) external returns (uint256 consumerId);

    function makePayment(
        uint256 _consumerId,
        string calldata _ipfsHash
    ) external payable;

    function updateConsumption(
        uint256 _consumerId,
        uint256 _consumption
    ) external;

    function withdrawBalance(
        uint256 _consumerId,
        uint256 _amount
    ) external;

    function getConsumer(
        uint256 _consumerId
    ) external view returns (WaterConsumer memory);

    function getPayment(
        uint256 _paymentId
    ) external view returns (Payment memory);

    function getConsumerByENS(
        string calldata _ensName
    ) external view returns (uint256 consumerId);
}

