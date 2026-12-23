# 常见报错排查

| 现象 | 常见原因 | 处理 |
|---|---|---|
| `401 Unauthorized` / `invalid api key` | Key 复制不全、带了空格或引号；环境变量没在新终端生效 | 重新复制；Windows 写入用户变量后需**重开终端** |
| `403` / `group not allowed` | Key 绑定的分组不包含该模型 | 用 `examples/check_models.sh` 查看可用模型，或新建绑定目标分组的 Key |
| `404 model_not_found` | 模型 ID 拼写错误，或客户端自动拼接了错误路径 | 模型 ID 以 `/v1/models` 返回为准；检查 Base URL 是否重复 `/v1/v1` |
| `429` / 额度不足 | Key 设置了总额度 / 日额度，或账户余额不足 | 在控制台调整 Key 限额或充值 |
| Claude Code 一直重试 / 空回复 | `ANTHROPIC_BASE_URL` 末尾带了 `/v1` | Claude Code 填根地址 `https://sub2api.wishtoapp.com`，不要带 `/v1` |
| Codex 报 `unsupported wire api` | Codex 版本较旧 | 升级 Codex CLI，或把 `wire_api` 改为 `chat` |
| 流式输出中途断开 | 本地代理 / 公司网关超时 | 增加客户端超时；关闭会截断 SSE 的代理插件 |
| 长上下文费用偏高 | 每轮都重新发送整段上下文 | 开启客户端缓存；超长文档可选按次计费的 Gemini 分组 |

仍未解决：在 [TG 交流群](https://t.me/wishtoken_group) 提问，或邮件 support@wishtoapp.com（请**不要**在公开场合粘贴完整 Key）。
