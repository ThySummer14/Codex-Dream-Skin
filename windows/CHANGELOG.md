# Changelog

## Unreleased — 2026-07-16

### 安全改进

- 启动 Codex 时显式把 CDP 绑定到 `127.0.0.1`，Injector 拒绝外部主机或错误端口的 WebSocket 目标。
- 启动和恢复时核对 Injector 的 Node 路径、脚本路径与进程启动时间，避免 PID 复用导致误杀其他进程。

### 测试

- 增加 CDP WebSocket 端点白名单回归测试。
