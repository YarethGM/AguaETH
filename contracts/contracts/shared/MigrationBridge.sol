// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/Pausable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

/**
 * @title MigrationBridge
 * @dev Bridge entre Scroll y Arbitrum para migrar datos y saldos
 */
contract MigrationBridge is Ownable, Pausable {
    using SafeERC20 for IERC20;

    struct MigrationRequest {
        uint256 requestId;
        address user;
        uint256 consumerId;
        uint256 amount;
        uint256 sourceChainId;
        uint256 targetChainId;
        bytes32 sourceTxHash;
        bool isCompleted;
        uint256 timestamp;
    }

    mapping(uint256 => MigrationRequest) public migrations;
    mapping(bytes32 => uint256) public txHashToMigration;
    
    uint256 public nextMigrationId;
    
    IERC20 public immutable stablecoin;
    address public immutable scrollContract;
    address public immutable arbitrumContract;
    
    uint256 public migrationFeeBps = 100; // 1%
    uint256 public constant MIN_MIGRATION_AMOUNT = 10 * 10**18;
    
    event MigrationRequested(
        uint256 indexed requestId,
        address indexed user,
        uint256 consumerId,
        uint256 amount,
        bytes32 sourceTxHash
    );
    
    event MigrationCompleted(
        uint256 indexed requestId,
        address indexed user,
        uint256 amount
    );
    
    event MigrationCancelled(uint256 indexed requestId);

    constructor(
        address _stablecoin,
        address _scrollContract,
        address _arbitrumContract
    ) {
        require(_stablecoin != address(0), "Invalid token");
        require(_scrollContract != address(0), "Invalid scroll");
        require(_arbitrumContract != address(0), "Invalid arbitrum");
        
        stablecoin = IERC20(_stablecoin);
        scrollContract = _scrollContract;
        arbitrumContract = _arbitrumContract;
    }

    /**
     * @dev Solicitar migración de Scroll a Arbitrum
     */
    function requestMigration(
        uint256 _consumerId,
        uint256 _amount,
        bytes32 _sourceTxHash
    ) external whenNotPaused returns (uint256 requestId) {
        require(_amount >= MIN_MIGRATION_AMOUNT, "Amount too low");
        require(txHashToMigration[_sourceTxHash] == 0, "Already migrated");
        
        // Verificar balance
        uint256 currentBalance = stablecoin.balanceOf(msg.sender);
        require(currentBalance >= _amount, "Insufficient balance");
        
        // Calcular fees
        uint256 fee = (_amount * migrationFeeBps) / 10000;
        uint256 migrationAmount = _amount - fee;
        
        requestId = nextMigrationId++;
        
        migrations[requestId] = MigrationRequest({
            requestId: requestId,
            user: msg.sender,
            consumerId: _consumerId,
            amount: migrationAmount,
            sourceChainId: block.chainid,
            targetChainId: 421613, // Arbitrum Goerli
            sourceTxHash: _sourceTxHash,
            isCompleted: false,
            timestamp: block.timestamp
        });
        
        txHashToMigration[_sourceTxHash] = requestId;
        
        // Transferir fondos (incluyendo fee)
        stablecoin.safeTransferFrom(msg.sender, address(this), _amount);
        
        emit MigrationRequested(requestId, msg.sender, _consumerId, migrationAmount, _sourceTxHash);
    }

    /**
     * @dev Completar migración (ejecutar en destino)
     */
    function completeMigration(
        uint256 _requestId,
        address _targetUser,
        uint256 _targetConsumerId
    ) external whenNotPaused {
        require(_requestId < nextMigrationId, "Invalid request");
        
        MigrationRequest storage migration = migrations[_requestId];
        require(!migration.isCompleted, "Already completed");
        require(migration.targetChainId == block.chainid, "Wrong chain");
        
        migration.isCompleted = true;
        
        // Transferir fondos al usuario en destino
        stablecoin.safeTransfer(_targetUser, migration.amount);
        
        emit MigrationCompleted(_requestId, _targetUser, migration.amount);
    }

    /**
     * @dev Cancelar migración pendiente
     */
    function cancelMigration(uint256 _requestId) external {
        require(_requestId < nextMigrationId, "Invalid request");
        
        MigrationRequest storage migration = migrations[_requestId];
        require(!migration.isCompleted, "Already completed");
        require(
            msg.sender == migration.user || msg.sender == owner(),
            "Not authorized"
        );
        
        // Devolver fondos (sin fee)
        uint256 fullAmount = migration.amount + (migration.amount * migrationFeeBps) / 10000;
        stablecoin.safeTransfer(migration.user, fullAmount);
        
        delete migrations[_requestId];
        
        emit MigrationCancelled(_requestId);
    }

    /**
     * @dev Obtener detalles de migración
     */
    function getMigration(uint256 _requestId) external view returns (MigrationRequest memory) {
        return migrations[_requestId];
    }

    // Configuración
    function setMigrationFee(uint256 _feeBps) external onlyOwner {
        require(_feeBps <= 500, "Fee too high"); // Max 5%
        migrationFeeBps = _feeBps;
    }

    function pause() external onlyOwner {
        _pause();
    }

    function unpause() external onlyOwner {
        _unpause();
    }

    /**
     * @dev Emergencia: retirar fondos
     */
    function emergencyWithdraw() external onlyOwner {
        uint256 balance = stablecoin.balanceOf(address(this));
        require(balance > 0, "No balance");
        stablecoin.safeTransfer(owner(), balance);
    }
}

