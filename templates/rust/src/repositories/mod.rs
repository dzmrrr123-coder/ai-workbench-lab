pub mod user_repository;

#[cfg(test)]
pub mod stub;

use std::sync::Arc;

use sqlx::PgPool;

pub use user_repository::{CreateUserInput, UpdateUserInput, User, UserRepositoryTrait};

#[cfg(test)]
pub use stub::StubUserRepository;

use user_repository::UserRepository;

/// Holds the data-access layer behind trait objects so the service layer can
/// be tested without a live PostgreSQL (see `stub`).
pub struct Repositories {
    pub user: Arc<dyn UserRepositoryTrait>,
}

impl Repositories {
    pub fn new(pool: PgPool) -> Self {
        Self {
            user: Arc::new(UserRepository::new(pool)),
        }
    }

    /// Test-only constructor: inject any UserRepositoryTrait implementation.
    #[cfg(test)]
    pub fn with_user(user: Arc<dyn UserRepositoryTrait>) -> Self {
        Self { user }
    }
}
