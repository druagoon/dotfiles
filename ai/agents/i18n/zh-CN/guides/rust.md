# Rust 指南

适用于 Rust 实现、重构、代码审查和新建 Rust 项目初始化。
优先遵循既有仓库惯例；以下默认规则仅在仓库未另行约定时生效，且绝不扩大授权范围。

## 工具链与基线

- 目标为最新稳定版 Rust 工具链（`>= 1.100`）及 Edition 2024，workspace 中使用 `resolver = "3"`，显式提交 `rust-toolchain.toml`（`minimal` profile + `clippy` + `rustfmt`）和 nightly `rustfmt.toml`（`cargo +nightly fmt`）。
- 二进制与库项目均提交 `Cargo.lock`，在验证与 CI 中要求 `--locked`；配置务实的 `[lints]` / `[workspace.lints]`，并通过 `cargo-deny`、Cargo 内置的 `unused_dependencies` lint 和 `cargo-shear` 强制依赖卫生。

## 类型、所有权与 API 设计

- 使用枚举与 newtype 建模封闭状态和已校验的领域值，使非法状态不可表达；对局部枚举，当新增变体应触发审查时，优先使用穷尽 `match` 而非兜底分支 `_ =>`。
- 函数参数优先借用（`&str`、`&[T]`、`&Path`，或在公共边界使用 `impl AsRef<Path>`），仅在存储、转换或转移所有权时获取拥有值；当结构化所有权已足够时，避免无谓的 `.clone()`、`String` 分配或 `Arc<Mutex<T>>`。
- 在语义合理的数据类型上派生标准 trait（`Debug`、`Clone`、`PartialEq`、`Eq`），通过 `From`/`TryFrom` 实现清晰的类型转换，并收紧模块可见性（默认 `pub(crate)`，仅在有意的 crate 边界暴露 `pub`）。
- 默认禁止 `unsafe`（`unsafe_code = "deny"`）；确有必要时（FFI 或经性能剖析确认的热路径），将其隔离在小的安全封装内，并用显式 `// SAFETY:` 注释记录所维护的每一条不变量。
- 仅在存在真实多态或外部 I/O 边界时引入 trait，不为 mock 内部具体辅助函数而套一层抽象。

## 错误处理、异步与并发

- 库与领域层使用 `thiserror` 定义类型化错误，二进制与 CLI 入口使用 `anyhow`（并在 I/O 与边界调用处附带 `.context(...)`）；当调用方需要按失败模式分支时，绝不丢弃错误源或返回不透明字符串。
- 绝不对不可信输入、用户配置或可能失败的 I/O 使用 `.unwrap()` 或 `.expect()`；将 `.expect("invariant: ...")` 保留给可证明的内部不变量和测试。
- 保持异步执行器非阻塞（用 `spawn_blocking` 卸载阻塞 I/O 或 CPU 密集任务），优先使用有界通道和结构化并发（`JoinSet` / 作用域任务）而非游离后台任务，并确保 `tokio::select!` 分支满足取消安全性（cancellation-safe）。

## 测试与依赖

- 单元测试放在私有不变量旁的 `#[cfg(test)] mod tests` 中，公共 API 或 CLI 契约测试放在 `tests/` 下；确定性地覆盖空值/零值输入、边界值和真实失败路径，不 mock 内部辅助实现。
- 在 `[workspace.dependencies]` 中集中管理 workspace 成员共享的依赖版本，同时将成员专属 feature 保持在本地且最小化（按需启用特定能力时设置 `default-features = false`）。
