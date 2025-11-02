use actix_web::{web, HttpResponse};
use crate::models::{ApiResponse, WaterConsumer, RegisterConsumerRequest};

pub async fn get_consumers() -> HttpResponse {
    // TODO: Implementar consulta a blockchain
    HttpResponse::Ok().json(ApiResponse::success(vec![] as Vec<WaterConsumer>))
}

pub async fn register_consumer(req: web::Json<RegisterConsumerRequest>) -> HttpResponse {
    // TODO: Llamar al contrato WaterPayment.registerConsumer
    let _req = req.into_inner();
    HttpResponse::Ok().json(ApiResponse::success("Registered".to_string()))
}

pub async fn get_consumer(path: web::Path<u64>) -> HttpResponse {
    let _id = path.into_inner();
    // TODO: Consultar contrato
    HttpResponse::Ok().json(ApiResponse::success(WaterConsumer {
        consumer_id: 0,
        ens_name: "test.aguapay.eth".to_string(),
        wallet: "0x...".to_string(),
        total_consumption: "0".to_string(),
        balance: "0".to_string(),
        is_active: true,
        last_payment_date: 0,
        monthly_rate: "500000000000000000000".to_string(),
    }))
}

pub async fn get_consumer_by_ens(path: web::Path<String>) -> HttpResponse {
    let _ens_name = path.into_inner();
    // TODO: Resolver ENS y consultar contrato
    HttpResponse::Ok().json(ApiResponse::success(WaterConsumer {
        consumer_id: 0,
        ens_name: _ens_name,
        wallet: "0x...".to_string(),
        total_consumption: "0".to_string(),
        balance: "0".to_string(),
        is_active: true,
        last_payment_date: 0,
        monthly_rate: "500000000000000000000".to_string(),
    }))
}

