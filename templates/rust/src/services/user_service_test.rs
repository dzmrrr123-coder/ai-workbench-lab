//! Service-layer tests. The repository is a stub, so these run with no
//! PostgreSQL. If `cargo test` ever demands a database, something has wired
//! the real repository into the service by accident.

use std::sync::Arc;

use uuid::Uuid;

use crate::{
    errors::AppError,
    repositories::{CreateUserInput, Repositories, StubUserRepository, UpdateUserInput},
    services::UserService,
};

fn service() -> UserService {
    UserService::new(Arc::new(Repositories::with_user(Arc::new(
        StubUserRepository::new(),
    ))))
}

fn input(email: &str, name: &str) -> CreateUserInput {
    CreateUserInput {
        email: email.to_string(),
        name: name.to_string(),
    }
}

#[tokio::test]
async fn create_user_happy_path() {
    let svc = service();
    let created = svc
        .create_user(input("a@example.com", "Ada"))
        .await
        .expect("create should succeed");

    assert_eq!(created.email, "a@example.com");
    assert_eq!(created.name, "Ada");
    assert_ne!(created.id, Uuid::nil());
}

#[tokio::test]
async fn create_user_rejects_invalid_email() {
    let svc = service();
    let err = svc
        .create_user(input("not-an-email", "Ada"))
        .await
        .expect_err("validator should reject the address");

    assert!(matches!(err, AppError::Validation(_)), "got {err:?}");
}

#[tokio::test]
async fn create_user_rejects_blank_name() {
    let svc = service();
    let err = svc
        .create_user(input("a@example.com", ""))
        .await
        .expect_err("validator should reject the name");

    assert!(matches!(err, AppError::Validation(_)), "got {err:?}");
}

#[tokio::test]
async fn create_user_rejects_duplicate_email() {
    let svc = service();
    svc.create_user(input("dup@example.com", "First"))
        .await
        .unwrap();

    let err = svc
        .create_user(input("dup@example.com", "Second"))
        .await
        .expect_err("duplicate email must be rejected");

    assert!(matches!(err, AppError::AlreadyExists(_)), "got {err:?}");
}

#[tokio::test]
async fn get_user_not_found() {
    let svc = service();
    let err = svc
        .get_user(Uuid::new_v4())
        .await
        .expect_err("unknown id must not be found");

    assert!(matches!(err, AppError::NotFound(_)), "got {err:?}");
}

#[tokio::test]
async fn update_user_rejects_email_owned_by_another() {
    let svc = service();
    let first = svc
        .create_user(input("first@example.com", "First"))
        .await
        .unwrap();
    svc.create_user(input("second@example.com", "Second"))
        .await
        .unwrap();

    let err = svc
        .update_user(
            first.id,
            UpdateUserInput {
                email: Some("second@example.com".to_string()),
                name: None,
            },
        )
        .await
        .expect_err("taking another user's address must be rejected");

    assert!(matches!(err, AppError::AlreadyExists(_)), "got {err:?}");
}

#[tokio::test]
async fn update_user_keeps_own_email() {
    let svc = service();
    let created = svc
        .create_user(input("me@example.com", "Old"))
        .await
        .unwrap();

    let updated = svc
        .update_user(
            created.id,
            UpdateUserInput {
                email: Some("me@example.com".to_string()),
                name: Some("New".to_string()),
            },
        )
        .await
        .expect("updating with your own address is not a conflict");

    assert_eq!(updated.name, "New");
    assert_eq!(updated.email, "me@example.com");
}

#[tokio::test]
async fn delete_user_not_found() {
    let svc = service();
    let err = svc
        .delete_user(Uuid::new_v4())
        .await
        .expect_err("unknown id must not be deleted");

    assert!(matches!(err, AppError::NotFound(_)), "got {err:?}");
}

#[tokio::test]
async fn delete_then_get_is_not_found() {
    let svc = service();
    let created = svc
        .create_user(input("gone@example.com", "Gone"))
        .await
        .unwrap();

    svc.delete_user(created.id).await.unwrap();

    let err = svc.get_user(created.id).await.unwrap_err();
    assert!(matches!(err, AppError::NotFound(_)), "got {err:?}");
}

#[tokio::test]
async fn list_users_returns_what_was_created() {
    let svc = service();
    svc.create_user(input("a@example.com", "A")).await.unwrap();
    svc.create_user(input("b@example.com", "B")).await.unwrap();

    let all = svc.list_users(100, 0).await.unwrap();
    assert_eq!(all.len(), 2);
}
