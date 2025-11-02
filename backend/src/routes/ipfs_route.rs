use actix_web::{web, HttpResponse};
use crate::models::ApiResponse;

pub async fn upload_file(_req: web::Json<serde_json::Value>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success("Qm...".to_string()))
}

pub async fn get_file(_path: web::Path<String>) -> HttpResponse {
    HttpResponse::Ok().json(ApiResponse::success("{}"))
}

