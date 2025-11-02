use std::env;
use anyhow::Result;

pub struct Config {
    pub port: u16,
    pub network: String,
    pub scroll_rpc_url: String,
    pub arbitrum_rpc_url: String,
    pub private_key: String,
    pub water_payment_scroll: String,
    pub water_payment_arbitrum: String,
    pub microcredit_scroll: String,
    pub community_savings_scroll: String,
    pub migration_bridge_arbitrum: String,
    pub usdc_address: String,
    pub dai_address: String,
    pub ipfs_gateway: String,
    pub redis_url: String,
    pub database_url: String,
}

impl Config {
    pub fn from_env() -> Result<Self> {
        Ok(Self {
            port: env::var("PORT")
                .unwrap_or_else(|_| "8080".to_string())
                .parse()?,
            network: env::var("NETWORK").unwrap_or_else(|_| "testnet".to_string()),
            scroll_rpc_url: env::var("SCROLL_RPC_URL")
                .unwrap_or_else(|_| "https://sepolia-rpc.scroll.io".to_string()),
            arbitrum_rpc_url: env::var("ARBITRUM_RPC_URL")
                .unwrap_or_else(|_| "https://goerli-rollup.arbitrum.io/rpc".to_string()),
            private_key: env::var("PRIVATE_KEY")
                .expect("PRIVATE_KEY must be set"),
            water_payment_scroll: env::var("WATER_PAYMENT_SCROLL")
                .unwrap_or_else(|_| "0x...".to_string()),
            water_payment_arbitrum: env::var("WATER_PAYMENT_ARBITRUM")
                .unwrap_or_else(|_| "0x...".to_string()),
            microcredit_scroll: env::var("MICROCREDIT_SCROLL")
                .unwrap_or_else(|_| "0x...".to_string()),
            community_savings_scroll: env::var("COMMUNITY_SAVINGS_SCROLL")
                .unwrap_or_else(|_| "0x...".to_string()),
            migration_bridge_arbitrum: env::var("MIGRATION_BRIDGE_ARBITRUM")
                .unwrap_or_else(|_| "0x...".to_string()),
            usdc_address: env::var("USDC_ADDRESS")
                .unwrap_or_else(|_| "0x...".to_string()),
            dai_address: env::var("DAI_ADDRESS")
                .unwrap_or_else(|_| "0x...".to_string()),
            ipfs_gateway: env::var("IPFS_GATEWAY")
                .unwrap_or_else(|_| "https://ipfs.io/ipfs/".to_string()),
            redis_url: env::var("REDIS_URL")
                .unwrap_or_else(|_| "redis://localhost:6379".to_string()),
            database_url: env::var("DATABASE_URL")
                .unwrap_or_else(|_| "postgresql://localhost/aguapay".to_string()),
        })
    }
}

