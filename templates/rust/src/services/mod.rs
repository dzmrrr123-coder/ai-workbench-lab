pub mod user_service;

#[cfg(test)]
mod user_service_test;

use std::sync::Arc;

pub use user_service::UserService;

use crate::repositories::Repositories;

pub struct Services {
    pub user: UserService,
}

impl Services {
    pub fn new(repositories: Arc<Repositories>) -> Self {
        Self {
            user: UserService::new(repositories),
        }
    }
}
