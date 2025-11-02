use actix_web::{web, HttpResponse};
use crate::models::ApiResponse;

pub async fn register_subdomain(_req: web::Json<crate::models::ENSRegistration>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success("Registered".to_string()))
}

pub async fn resolve_name(_path: web::Path<String>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success("0x...".to_string()))
}

pub async fn reverse_resolve(_path: web::Path<String>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success("name.aguapay.eth".to_string()))
}

pub async fn get_records(_path: web::Path<String>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success(serde_json::json!({})))
}

