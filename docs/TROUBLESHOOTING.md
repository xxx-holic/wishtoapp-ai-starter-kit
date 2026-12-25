# 常见报错排查

| 现象 | 常见原因 | 处理 |
|---|---|---|
| `401 Unauthorized` / `invalid api key` | Key 复制不全、过期，或另开了不继承临时配置的终端 | 核对网关和密钥状态，重新运行启动器，在隐藏提示中输入，不要将密钥发到工单里 |
| 启动器拒绝地址或未找到客户端 | 地址格式不符或客户端没有安装 | Claude Code 用 HTTPS 根地址，Codex 末尾加 `/v1`；检查终端能否找到工具，并下载完整的 scripts 目录 |
| `403` / `group not allowed` | Key 绑定的分组不包含该模型 | 用 `examples/check_models.sh` 查看可用模型，或新建绑定目标分组的 Key |
| `404 model_not_found` | 模型 ID 拼写错误，或客户端自动拼接了错误路径 | 模型 ID 以 `/v1/models` 返回为准；检查 Base URL 是否重复 `/v1/v1` |
| `429` / 额度不足 | Key 设置了总额度 / 日额度，或账户余额不足 | 在控制台调整 Key 限额或充值 |
| Claude Code 一直重试 / 空回复 | `ANTHROPIC_BASE_URL` 末尾带了 `/v1` | Claude Code 填根地址 `https://sub2api.wishtoapp.com`，不要带 `/v1` |
| Codex 报 `unsupported wire api` | 客户端或网关不支持 Responses 协议 | 核对 Codex CLI 版本及网关的 Responses 支持，不要覆盖原配置 |
| 流式输出中途断开 | 本地代理 / 公司网关超时 | 增加客户端超时；关闭会截断 SSE 的代理插件 |
| 长上下文费用偏高 | 每轮都重新发送整段上下文 | 开启客户端缓存；超长文档可选按次计费的 Gemini 分组 |

仍未解决：在 [TG 交流群](https://t.me/wishtoken_group) 提问，或邮件 support@wishtoapp.com（请**不要**在公开场合粘贴完整 Key）。
