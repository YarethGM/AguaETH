use serde::{Deserialize, Serialize};
use std::collections::HashMap;

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct WaterConsumer {
    pub consumer_id: u64,
    pub ens_name: String,
    pub wallet: String,
    pub total_consumption: String,
    pub balance: String,
    pub is_active: bool,
    pub last_payment_date: u64,
    pub monthly_rate: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Payment {
    pub consumer_id: u64,
    pub amount: String,
    pub timestamp: u64,
    pub ipfs_hash: String,
    pub is_completed: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct PaymentRequest {
    pub consumer_id: u64,
    pub amount: String,
    pub payment_method: PaymentMethod,
    pub ipfs_hash: Option<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum PaymentMethod {
    Native,
    USDC,
    DAI,
    Other,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct RegisterConsumerRequest {
    pub ens_name: String,
    pub wallet: String,
    pub monthly_rate: Option<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct MicrocreditRequest {
    pub consumer_id: u64,
    pub requested_amount: String,
    pub duration_days: u64,
    pub reason: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct SavingsDeposit {
    pub consumer_id: u64,
    pub amount: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ENSRegistration {
    pub subdomain: String,
    pub resolver: String,
    pub owner: String,
    pub ttl: Option<u64>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ApiResponse<T> {
    pub success: bool,
    pub data: Option<T>,
    pub error: Option<String>,
}

impl<T> ApiResponse<T> {
    pub fn success(data: T) -> Self {
        Self {
            success: true,
            data: Some(data),
            error: None,
        }
    }

    pub fn error(message: String) -> Self {
        Self {
            success: false,
            data: None,
            error: Some(message),
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct TransactionStatus {
    pub tx_hash: String,
    pub status: TransactionState,
    pub block_number: Option<u64>,
    pub gas_used: Option<String>,
    pub error: Option<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum TransactionState {
    Pending,
    Confirmed,
    Failed,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct MigrationRequest {
    pub consumer_id: u64,
    pub amount: String,
    pub source_chain: String,
    pub target_chain: String,
    pub source_tx_hash: String,
}

