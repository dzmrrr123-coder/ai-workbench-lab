use config::{Config as SettingsBuilder, Environment, File};
use serde::Deserialize;
use std::time::Duration;

/// Application settings.
///
/// Every field has a serde default. Without them `try_deserialize` fails on
/// the first missing key, so the server refuses to start unless the
/// environment supplies *everything* -- including `env`, which is documented
/// as defaulting to development.
///
/// The module is `settings`, not `config`, on purpose: a module named `config`
/// shadows the `config` crate inside its own body, so `Config::builder()`
/// would resolve to this file's `Config` and fail to compile.
#[derive(Debug, Clone, Deserialize)]
pub struct Settings {
    #[serde(default = "default_env")]
    pub env: String,
    #[serde(default = "default_port")]
    pub port: u16,
    #[serde(default = "default_database_url")]
    pub database_url: String,
    #[serde(default = "default_jwt_secret")]
    pub jwt_secret: String,
    #[serde(default = "default_jwt_expiration")]
    pub jwt_expiration: Duration,
}

fn default_env() -> String {
    "development".to_string()
}

fn default_port() -> u16 {
    8080
}

fn default_database_url() -> String {
    "postgres://user:pass@localhost:5432/db".to_string()
}

fn default_jwt_secret() -> String {
    "dev-secret-change-in-production".to_string()
}

fn default_jwt_expiration() -> Duration {
    Duration::from_secs(60 * 60 * 24)
}

impl Settings {
    pub fn load() -> anyhow::Result<Self> {
        let env = std::env::var("ENV").unwrap_or_else(|_| "development".to_string());

        let cfg = SettingsBuilder::builder()
            .add_source(File::with_name("config/default").required(false))
            .add_source(File::with_name(&format!("config/{env}")).required(false))
            .add_source(Environment::with_prefix("APP").separator("__"))
            .build()?;

        cfg.try_deserialize::<Settings>()
            .map_err(|e| anyhow::anyhow!("config error: {e}"))
    }
}
