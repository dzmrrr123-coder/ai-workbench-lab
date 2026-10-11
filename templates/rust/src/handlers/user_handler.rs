use axum::extract::State;
use std::sync::Arc;
use utoipa::{IntoParams, ToSchema};

use uuid::Uuid;

use crate::{
    errors::AppResult,
    repositories::{CreateUserInput, UpdateUserInput, User},
    services::Services,
};

use crate::AppState;

/// The handlers take the whole AppState rather than Arc<Services>. The router
/// is Router<AppState>; a Router<Arc<Services>> cannot nest into it, and axum
/// reports that as a type mismatch in create_router rather than here.
type SharedState = State<AppState>;

// Query params are read straight off these fields by axum's Query extractor;
// the bounds below are enforced in UserService::list_users, not here.
#[derive(Debug, serde::Deserialize, IntoParams)]
pub struct ListUsersQuery {
    pub limit: Option<i64>,
    pub offset: Option<i64>,
}

#[derive(Debug, serde::Deserialize, validator::Validate, ToSchema)]
pub struct CreateUserRequest {
    #[validate(email)]
    pub email: String,
    #[validate(length(min = 1, max = 255))]
    pub name: String,
}

#[derive(Debug, Default, serde::Deserialize, validator::Validate, ToSchema)]
pub struct UpdateUserRequest {
    #[validate(email)]
    pub email: Option<String>,
    #[validate(length(min = 1, max = 255))]
    pub name: Option<String>,
}

#[derive(Debug, serde::Serialize, ToSchema)]
pub struct UserResponse {
    pub id: Uuid,
    pub email: String,
    pub name: String,
    pub created_at: String,
    pub updated_at: String,
}

impl From<User> for UserResponse {
    fn from(user: User) -> Self {
        Self {
            id: user.id,
            email: user.email,
            name: user.name,
            created_at: user.created_at.to_rfc3339(),
            updated_at: user.updated_at.to_rfc3339(),
        }
    }
}

fn services(state: &AppState) -> Arc<Services> {
    state.services.clone()
}

#[utoipa::path(
    get,
    path = "/api/v1/users",
    params(ListUsersQuery),
    responses((status = 200, description = "List users")),
    tag = "users"
)]
pub async fn list_users(
    State(state): SharedState,
    axum::extract::Query(query): axum::extract::Query<ListUsersQuery>,
) -> AppResult<axum::Json<Vec<UserResponse>>> {
    let limit = query.limit.unwrap_or(20);
    let offset = query.offset.unwrap_or(0);

    let users = services(&state).user.list_users(limit, offset).await?;
    Ok(axum::Json(
        users.into_iter().map(UserResponse::from).collect(),
    ))
}

#[utoipa::path(
    post,
    path = "/api/v1/users",
    request_body = CreateUserRequest,
    responses((status = 201, description = "User created")),
    tag = "users"
)]
pub async fn create_user(
    State(state): SharedState,
    axum::Json(request): axum::Json<CreateUserRequest>,
) -> AppResult<(axum::http::StatusCode, axum::Json<UserResponse>)> {
    let input = CreateUserInput {
        email: request.email,
        name: request.name,
    };

    let user = services(&state).user.create_user(input).await?;
    Ok((
        axum::http::StatusCode::CREATED,
        axum::Json(UserResponse::from(user)),
    ))
}

#[utoipa::path(
    get,
    path = "/api/v1/users/{id}",
    params(("id" = Uuid, Path)),
    responses((status = 200, description = "Get user")),
    tag = "users"
)]
pub async fn get_user(
    State(state): SharedState,
    axum::extract::Path(id): axum::extract::Path<Uuid>,
) -> AppResult<axum::Json<UserResponse>> {
    let user = services(&state).user.get_user(id).await?;
    Ok(axum::Json(UserResponse::from(user)))
}

#[utoipa::path(
    put,
    path = "/api/v1/users/{id}",
    params(("id" = Uuid, Path)),
    request_body = UpdateUserRequest,
    responses((status = 200, description = "User updated")),
    tag = "users"
)]
pub async fn update_user(
    State(state): SharedState,
    axum::extract::Path(id): axum::extract::Path<Uuid>,
    axum::Json(request): axum::Json<UpdateUserRequest>,
) -> AppResult<axum::Json<UserResponse>> {
    let input = UpdateUserInput {
        email: request.email,
        name: request.name,
    };

    let user = services(&state).user.update_user(id, input).await?;
    Ok(axum::Json(UserResponse::from(user)))
}

#[utoipa::path(
    delete,
    path = "/api/v1/users/{id}",
    params(("id" = Uuid, Path)),
    responses((status = 204, description = "User deleted")),
    tag = "users"
)]
pub async fn delete_user(
    State(state): SharedState,
    axum::extract::Path(id): axum::extract::Path<Uuid>,
) -> AppResult<axum::http::StatusCode> {
    services(&state).user.delete_user(id).await?;
    Ok(axum::http::StatusCode::NO_CONTENT)
}
