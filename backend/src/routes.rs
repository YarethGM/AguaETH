use actix_web::{web, HttpResponse};

mod consumers;
mod payments;
mod microcredit;
mod savings;
mod ens_route;
mod ipfs_route;
mod migrations;

pub fn configure_routes(cfg: &mut web::ServiceConfig) {
    cfg.service(
        web::scope("/api/v1")
            // Consumidores y pagos
            .route("/consumers", web::get().to(consumers::get_consumers))
            .route("/consumers", web::post().to(consumers::register_consumer))
            .route("/consumers/{id}", web::get().to(consumers::get_consumer))
            .route("/consumers/ens/{ens_name}", web::get().to(consumers::get_consumer_by_ens))
            
            // Pagos
            .route("/payments", web::post().to(payments::make_payment))
            .route("/payments/{consumer_id}", web::get().to(payments::get_payments))
            .route("/payments/batch", web::post().to(payments::make_batch_payment))
            
            // Microcréditos
            .route("/microcredit/apply", web::post().to(microcredit::apply_for_loan))
            .route("/microcredit/approve", web::post().to(microcredit::approve_loan))
            .route("/microcredit/pay", web::post().to(microcredit::make_payment))
            .route("/microcredit/loans/{consumer_id}", web::get().to(microcredit::get_loans))
            .route("/microcredit/fund/contribute", web::post().to(microcredit::contribute_to_fund))
            
            // Ahorro comunitario
            .route("/savings/account/{consumer_id}", web::post().to(savings::create_account))
            .route("/savings/deposit", web::post().to(savings::deposit))
            .route("/savings/withdraw", web::post().to(savings::withdraw))
            .route("/savings/balance/{consumer_id}", web::get().to(savings::get_balance))
            
            // ENS
            .route("/ens/register", web::post().to(ens_route::register_subdomain))
            .route("/ens/resolve/{name}", web::get().to(ens_route::resolve_name))
            .route("/ens/reverse/{address}", web::get().to(ens_route::reverse_resolve))
            .route("/ens/records/{name}", web::get().to(ens_route::get_records))
            
            // IPFS
            .route("/ipfs/upload", web::post().to(ipfs_route::upload_file))
            .route("/ipfs/{hash}", web::get().to(ipfs_route::get_file))
            
            // Migraciones
            .route("/migrations/request", web::post().to(migrations::request_migration))
            .route("/migrations/complete", web::post().to(migrations::complete_migration))
            .route("/migrations/status/{request_id}", web::get().to(migrations::get_migration_status))
            
            // Health check
            .route("/health", web::get().to(health_check))
    );
}

async fn health_check() -> HttpResponse {
    HttpResponse::Ok().json(serde_json::json!({
        "status": "healthy",
        "service": "AquaPay Backend",
        "version": "1.0.0"
    }))
}

