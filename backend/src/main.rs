use actix_web::{middleware, App, HttpServer};
use std::env;
use tracing_subscriber;

mod blockchain;
mod routes;
mod ens;
mod ipfs;
mod models;
mod config;

use config::Config;

#[actix_web::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    dotenv::dotenv().ok();
    
    tracing_subscriber::fmt::init();
    
    let config = Config::from_env()?;
    
    log::info!("🚀 Starting AquaPay Backend");
    log::info!("Network: {}", config.network);
    log::info!("Scroll RPC: {}", config.scroll_rpc_url);
    log::info!("Arbitrum RPC: {}", config.arbitrum_rpc_url);

    HttpServer::new(move || {
        App::new()
            .wrap(middleware::Logger::default())
            .wrap(
                actix_cors::Cors::default()
                    .allow_any_origin()
                    .allow_any_method()
                    .allow_any_header()
                    .supports_credentials(),
            )
            .configure(routes::configure_routes)
    })
    .bind(("0.0.0.0", config.port))?
    .run()
    .await?;

    Ok(())
}

