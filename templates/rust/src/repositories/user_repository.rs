use async_trait::async_trait;
use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use sqlx::{FromRow, PgPool};
use uuid::Uuid;

use crate::errors::AppError;

#[derive(Debug, Clone, FromRow, Serialize, Deserialize)]
pub struct User {
    pub id: Uuid,
    pub email: String,
    pub name: String,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}

#[derive(Debug, Deserialize, validator::Validate)]
pub struct CreateUserInput {
    #[validate(email)]
    pub email: String,
    #[validate(length(min = 1, max = 255))]
    pub name: String,
}

#[derive(Debug, Default, Deserialize, validator::Validate)]
pub struct UpdateUserInput {
    #[validate(email)]
    pub email: Option<String>,
    #[validate(length(min = 1, max = 255))]
    pub name: Option<String>,
}

#[async_trait]
pub trait UserRepositoryTrait: Send + Sync {
    async fn create(&self, input: CreateUserInput) -> Result<User, AppError>;
    async fn get_by_id(&self, id: Uuid) -> Result<User, AppError>;
    async fn get_by_email(&self, email: &str) -> Result<User, AppError>;
    async fn list(&self, limit: i64, offset: i64) -> Result<Vec<User>, AppError>;
    async fn update(&self, id: Uuid, input: UpdateUserInput) -> Result<User, AppError>;
    async fn delete(&self, id: Uuid) -> Result<(), AppError>;
}

pub struct UserRepository {
    pool: PgPool,
}

impl UserRepository {
    pub fn new(pool: PgPool) -> Self {
        Self { pool }
    }
}

const SELECT_COLUMNS: &str = "id, email, name, created_at, updated_at";

/// These queries are checked at RUNTIME (`query_as::<_, User>`) rather than at
/// compile time (`query_as!` macro).
///
/// The macro form needs either DATABASE_URL at compile time or a populated
/// .sqlx/ cache from `cargo sqlx prepare`, so a fresh clone cannot build until
/// a database exists. The runtime form compiles anywhere and still binds and
/// maps the row into `User`. To move to compile-time checking, switch each
/// call to `query_as!` and commit the generated .sqlx directory.
#[async_trait]
impl UserRepositoryTrait for UserRepository {
    async fn create(&self, input: CreateUserInput) -> Result<User, AppError> {
        sqlx::query_as::<_, User>(
            "INSERT INTO users (id, email, name, created_at, updated_at) \
             VALUES ($1, $2, $3, NOW(), NOW()) RETURNING id, email, name, created_at, updated_at",
        )
        .bind(Uuid::new_v4())
        .bind(&input.email)
        .bind(&input.name)
        .fetch_one(&self.pool)
        .await
        .map_err(AppError::from)
    }

    async fn get_by_id(&self, id: Uuid) -> Result<User, AppError> {
        sqlx::query_as::<_, User>(&format!("SELECT {SELECT_COLUMNS} FROM users WHERE id = $1"))
            .bind(id)
            .fetch_optional(&self.pool)
            .await?
            .ok_or_else(|| AppError::NotFound(format!("User with id {id} not found")))
    }

    async fn get_by_email(&self, email: &str) -> Result<User, AppError> {
        sqlx::query_as::<_, User>(&format!(
            "SELECT {SELECT_COLUMNS} FROM users WHERE email = $1"
        ))
        .bind(email)
        .fetch_optional(&self.pool)
        .await?
        .ok_or_else(|| AppError::NotFound(format!("User with email {email} not found")))
    }

    async fn list(&self, limit: i64, offset: i64) -> Result<Vec<User>, AppError> {
        let limit = limit.clamp(1, 100);
        let offset = offset.max(0);

        sqlx::query_as::<_, User>(&format!(
            "SELECT {SELECT_COLUMNS} FROM users ORDER BY created_at DESC LIMIT $1 OFFSET $2"
        ))
        .bind(limit)
        .bind(offset)
        .fetch_all(&self.pool)
        .await
        .map_err(AppError::from)
    }

    async fn update(&self, id: Uuid, input: UpdateUserInput) -> Result<User, AppError> {
        sqlx::query_as::<_, User>(
            "UPDATE users SET email = COALESCE($1, email), name = COALESCE($2, name), \
             updated_at = NOW() WHERE id = $3 RETURNING id, email, name, created_at, updated_at",
        )
        .bind(input.email)
        .bind(input.name)
        .bind(id)
        .fetch_optional(&self.pool)
        .await?
        .ok_or_else(|| AppError::NotFound(format!("User with id {id} not found")))
    }

    async fn delete(&self, id: Uuid) -> Result<(), AppError> {
        let result = sqlx::query("DELETE FROM users WHERE id = $1")
            .bind(id)
            .execute(&self.pool)
            .await?;

        if result.rows_affected() == 0 {
            return Err(AppError::NotFound(format!("User with id {id} not found")));
        }
        Ok(())
    }
}
