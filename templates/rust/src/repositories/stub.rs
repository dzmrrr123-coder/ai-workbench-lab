use async_trait::async_trait;
use std::sync::Mutex;

use chrono::Utc;
use uuid::Uuid;

use crate::errors::AppError;
use crate::repositories::{CreateUserInput, UpdateUserInput, User, UserRepositoryTrait};

/// In-memory stand-in so the service layer can be tested without PostgreSQL.
#[derive(Default)]
pub struct StubUserRepository {
    users: Mutex<Vec<User>>,
}

impl StubUserRepository {
    pub fn new() -> Self {
        Self::default()
    }

    fn find_by_email(&self, email: &str) -> Option<User> {
        self.users
            .lock()
            .expect("stub mutex poisoned")
            .iter()
            .find(|u| u.email == email)
            .cloned()
    }
}

#[async_trait]
impl UserRepositoryTrait for StubUserRepository {
    async fn create(&self, input: CreateUserInput) -> Result<User, AppError> {
        if self.find_by_email(&input.email).is_some() {
            return Err(AppError::AlreadyExists(format!(
                "Email {} already registered",
                input.email
            )));
        }
        let now = Utc::now();
        let user = User {
            id: Uuid::new_v4(),
            email: input.email,
            name: input.name,
            created_at: now,
            updated_at: now,
        };
        self.users
            .lock()
            .expect("stub mutex poisoned")
            .push(user.clone());
        Ok(user)
    }

    async fn get_by_id(&self, id: Uuid) -> Result<User, AppError> {
        self.users
            .lock()
            .expect("stub mutex poisoned")
            .iter()
            .find(|u| u.id == id)
            .cloned()
            .ok_or_else(|| AppError::NotFound(format!("User with id {id} not found")))
    }

    async fn get_by_email(&self, email: &str) -> Result<User, AppError> {
        self.find_by_email(email)
            .ok_or_else(|| AppError::NotFound(format!("User with email {email} not found")))
    }

    async fn list(&self, _limit: i64, _offset: i64) -> Result<Vec<User>, AppError> {
        Ok(self.users.lock().expect("stub mutex poisoned").clone())
    }

    async fn update(&self, id: Uuid, input: UpdateUserInput) -> Result<User, AppError> {
        let mut users = self.users.lock().expect("stub mutex poisoned");
        let user = users
            .iter_mut()
            .find(|u| u.id == id)
            .ok_or_else(|| AppError::NotFound(format!("User with id {id} not found")))?;
        if let Some(email) = input.email {
            user.email = email;
        }
        if let Some(name) = input.name {
            user.name = name;
        }
        user.updated_at = Utc::now();
        Ok(user.clone())
    }

    async fn delete(&self, id: Uuid) -> Result<(), AppError> {
        let mut users = self.users.lock().expect("stub mutex poisoned");
        let before = users.len();
        users.retain(|u| u.id != id);
        if users.len() == before {
            return Err(AppError::NotFound(format!("User with id {id} not found")));
        }
        Ok(())
    }
}
