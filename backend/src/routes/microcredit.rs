use actix_web::{web, HttpResponse};
use crate::models::ApiResponse;

pub async fn apply_for_loan(req: web::Json<crate::models::MicrocreditRequest>) -> HttpResponse {
    let _req = req.into_inner();
    HttpResponse::Ok().json(ApiResponse::success("Applied".to_string()))
}

pub async fn approve_loan(_req: web::Json<serde_json::Value>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success("Approved".to_string()))
}

pub async fn make_payment(_req: web::Json<serde_json::Value>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success("Payment made".to_string()))
}

pub async fn get_loans(_path: web::Path<u64>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success(vec![]))
}

pub async fn contribute_to_fund(_req: web::Json<serde_json::Value>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success("Contributed".to_string()))
}

