# WishToApp AI Starter Kit · Claude Code / Codex CLI / Cherry Studio 一键接入工具包

> 零基础 3 分钟把 **Claude Code、OpenAI Codex CLI、Cherry Studio、Cline / Roo Code、Cursor、OpenAI SDK** 接到兼容 OpenAI / Anthropic 协议的 API 网关。
> 默认示例使用 [码愿 WishToApp API 中转](https://sub2api.wishtoapp.com/?utm_source=github&utm_medium=starter_kit)（32 个公开分组 / 289 款模型，人民币 1:1 计价），也可以把 `BASE_URL` 换成任何兼容网关。

- 在线配置生成器 & 省钱计算器 & 本地 2FA 工具：<https://tools.wishtoapp.com/?utm_source=github>
- 模型广场与实时价格：<https://sub2api.wishtoapp.com/model-plaza>
- 机器可读价格快照（ai-transit.v1）：<https://sub2api.wishtoapp.com/api/public/transit/v1/snapshot>

## 不调用模型，先估算用量

```bash
python -X utf8 scripts/api_budget.py gemini-3.8-flash --calls 500 --input 2000 --output 500 --days 30
```

Python 3.9+，仅标准库。在线模式只下载[公开价目 JSON](https://tools.wishtoapp.com/data/estimate.json)，不发送用量、提示词或密钥。下载后加 `--catalog estimate.json` 可离线运行。结果按分组和上下文档位逐条列出，请选择符合单次用量的档位；不含缓存、工具或图片费用。[浏览器计算器](https://tools.wishtoapp.com/go/estimate?s=starter_kit)

## 目录

| 文件 | 用途 |
|---|---|
| `scripts/setup-claude-code.ps1` / `.sh` | 交互式写入 `ANTHROPIC_BASE_URL` / `ANTHROPIC_AUTH_TOKEN`（Windows / macOS / Linux） |
| `scripts/setup-codex.ps1` / `.sh` | 生成 `~/.codex/config.toml` provider 配置并写入 `OPENAI_API_KEY` |
| `examples/python_openai.py` | Python OpenAI SDK 最小示例（含流式） |
| `examples/node_openai.mjs` | Node.js OpenAI SDK 最小示例 |
| `examples/anthropic_messages.sh` | curl 调用 Anthropic Messages 协议 |
| `examples/check_models.sh` | 列出当前 Key 可用模型 |
| `docs/TROUBLESHOOTING.md` | 401 / 403 / 429 / model_not_found / 流式中断等常见报错排查 |

## 快速开始

1. 在网关控制台创建 API Key（或用兑换码充值后创建）。
2. 选择你的工具运行对应脚本：

```powershell
# Windows PowerShell
irm https://raw.githubusercontent.com/xxx-holic/wishtoapp-ai-starter-kit/main/scripts/setup-claude-code.ps1 | iex
```

```bash
# macOS / Linux
curl -fsSL https://raw.githubusercontent.com/xxx-holic/wishtoapp-ai-starter-kit/main/scripts/setup-claude-code.sh | bash
```

脚本只会在本机写入环境变量 / 配置文件，**不会上传你的 Key**。也可以手动配置：

### Claude Code

```bash
export ANTHROPIC_BASE_URL="https://sub2api.wishtoapp.com"
export ANTHROPIC_AUTH_TOKEN="sk-你的Key"
claude
```

### OpenAI Codex CLI（`~/.codex/config.toml`）

```toml
model = "gpt-6-astra"
model_provider = "wishtoapp"

[model_providers.wishtoapp]
name = "WishToApp Relay"
base_url = "https://sub2api.wishtoapp.com/v1"
env_key = "OPENAI_API_KEY"
```

### Cherry Studio / ChatBox / Cline / Roo Code / Cursor

| 字段 | 值 |
|---|---|
| 接口类型 | OpenAI 兼容（Claude 也可选 Anthropic） |
| API 地址 | `https://sub2api.wishtoapp.com/v1`（客户端自动补 `/v1` 时填不带 `/v1` 的根地址） |
| API Key | `sk-你的Key` |
| 模型 | 从 `/v1/models` 返回列表中选择，例如 `claude-sonnet-5-5`、`gpt-6-astra`、`deepseek-v4-pro`、`gemini-3.1-pro` |

> 不同分组可用的模型不同：Key 绑定哪个分组，就只能调用该分组内的模型。用 `examples/check_models.sh` 查看。

## 选型建议（按使用场景）

| 场景 | 建议 |
|---|---|
| Claude Code 重度编码 | Claude 系列分组；需要原生签名续聊选「真签0注入」类分组 |
| 日常 GPT / Codex | ChatGPT-Pro 稳定 / 企业分组 |
| 超长上下文整仓分析 | Gemini 按次计费分组（按请求计价，不按输入长度） |
| 极致性价比 | DeepSeek / Kimi / GLM 特惠分组 |

具体倍率以[模型广场](https://sub2api.wishtoapp.com/model-plaza)实时数据为准。

## 贡献

欢迎提交 PR 补充更多客户端（Zed、Continue、OpenWebUI、LobeChat、Dify 等）的接入说明。

## License

MIT
