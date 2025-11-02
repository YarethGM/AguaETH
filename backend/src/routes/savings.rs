use actix_web::{web, HttpResponse};
use crate::models::ApiResponse;

pub async fn create_account(_path: web::Path<u64>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success("Created".to_string()))
}

pub async fn deposit(_req: web::Json<crate::models::SavingsDeposit>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success("Deposited".to_string()))
}

pub async fn withdraw(_req: web::Json<crate::models::SavingsDeposit>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success("Withdrawn".to_string()))
}

pub async fn get_balance(_path: web::Path<u64>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success("0".to_string()))
}

