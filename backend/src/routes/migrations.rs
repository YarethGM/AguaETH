use actix_web::{web, HttpResponse};
use crate::models::ApiResponse;

pub async fn request_migration(_req: web::Json<crate::models::MigrationRequest>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success("Requested".to_string()))
}

pub async fn complete_migration(_req: web::Json<serde_json::Value>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success("Completed".to_string()))
}

pub async fn get_migration_status(_path: web::Path<u64>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success(serde_json::json!({})))
}

