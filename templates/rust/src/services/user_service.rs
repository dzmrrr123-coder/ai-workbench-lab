use std::sync::Arc;

use uuid::Uuid;
use validator::Validate;

use crate::{
    errors::AppError,
    repositories::{CreateUserInput, Repositories, UpdateUserInput, User},
};

pub struct UserService {
    repositories: Arc<Repositories>,
}

impl UserService {
    pub fn new(repositories: Arc<Repositories>) -> Self {
        Self { repositories }
    }

    pub async fn create_user(&self, input: CreateUserInput) -> Result<User, AppError> {
        // Validate here, at the trust boundary, NOT in the repository. If the
        // repository owns validation then any other implementation (a stub, a
        // cache, a different backend) silently accepts invalid input.
        input.validate()?;

        if self
            .repositories
            .user
            .get_by_email(&input.email)
            .await
            .is_ok()
        {
            return Err(AppError::AlreadyExists(format!(
                "Email {} already registered",
                input.email
            )));
        }

        self.repositories.user.create(input).await
    }

    pub async fn get_user(&self, id: Uuid) -> Result<User, AppError> {
        self.repositories.user.get_by_id(id).await
    }

    pub async fn get_user_by_email(&self, email: &str) -> Result<User, AppError> {
        self.repositories.user.get_by_email(email).await
    }

    pub async fn list_users(&self, limit: i64, offset: i64) -> Result<Vec<User>, AppError> {
        self.repositories.user.list(limit, offset).await
    }

    pub async fn update_user(&self, id: Uuid, input: UpdateUserInput) -> Result<User, AppError> {
        input.validate()?;

        // Confirm the target exists before writing.
        self.repositories.user.get_by_id(id).await?;

        // Changing to an address owned by somebody else is a conflict;
        // keeping your own address is not.
        if let Some(email) = &input.email {
            if let Ok(existing) = self.repositories.user.get_by_email(email).await {
                if existing.id != id {
                    return Err(AppError::AlreadyExists(format!(
                        "Email {email} already registered"
                    )));
                }
            }
        }

        self.repositories.user.update(id, input).await
    }

    pub async fn delete_user(&self, id: Uuid) -> Result<(), AppError> {
        self.repositories.user.delete(id).await
    }
}
