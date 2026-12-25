<img src="docs/wishtoapp-logo.png" alt="码愿 WishToApp" width="64" height="64">

# WishToApp AI Starter Kit · Claude Code / Codex CLI / Cherry Studio 一键接入工具包

> 零基础 3 分钟把 **Claude Code、OpenAI Codex CLI、Cherry Studio、Cline / Roo Code、Cursor、OpenAI SDK** 接到兼容 OpenAI / Anthropic 协议的 API 网关。
> 默认示例使用 [码愿 WishToApp API 中转](https://sub2api.wishtoapp.com/?utm_source=github&utm_medium=starter_kit)（[当前分组和倍率](https://sub2api.wishtoapp.com/model-plaza)，人民币 1:1 计价），也可以把 `BASE_URL` 换成任何兼容网关。

- 在线配置生成器 & 省钱计算器 & 本地 2FA 工具：<https://tools.wishtoapp.com/?utm_source=github>
- 模型广场与实时价格：<https://sub2api.wishtoapp.com/model-plaza>
- 机器可读价格快照（ai-transit.v1）：<https://sub2api.wishtoapp.com/api/public/transit/v1/snapshot>

## 不调用模型，先估算用量

```bash
python -X utf8 scripts/api_budget.py gemini-3.8-flash --calls 500 --input 2000 --output 500 --days 30
```

Python 3.9+，仅标准库。在线模式只下载[公开价目 JSON](https://tools.wishtoapp.com/data/estimate.json)，不发送用量、提示词或密钥。下载后加 `--catalog estimate.json` 可离线运行。结果按分组和上下文档位逐条列出，请选择符合单次用量的档位；不含缓存、工具或图片费用。[浏览器计算器](https://tools.wishtoapp.com/go/estimate?s=starter_kit)

### 可复现的离线算例

运行 `python scripts/api_budget.py demo-model --catalog examples/demo.json`。样例价格是为核对算式虚构的数字，不是实际报价。默认每天 500 次、每次输入 2,000 / 输出 500 个 token，30 天共 3,000 万输入和 750 万输出。按样例的每百万输入 1 元、输出 3 元计算，结果为 30 × 1 + 7.5 × 3 = 52.5 元。

![离线预算计算器输出：示例每月 15000 次，合计 52.50 元，不是实际报价](docs/budget-example.svg)

## 目录

| 文件 | 用途 |
|---|---|
| `scripts/setup-claude-code.ps1` / `.sh` | 为本次 Claude Code 进程提供网关地址与凭据 |
| `scripts/setup-codex.ps1` / `.sh` | 通过命令行临时选择 Codex provider，密钥从进程环境读取，不覆盖配置文件 |
| `examples/python_openai.py` | Python OpenAI SDK 最小示例（含流式） |
| `examples/node_openai.mjs` | Node.js OpenAI SDK 最小示例 |
| `examples/anthropic_messages.sh` | curl 调用 Anthropic Messages 协议 |
| `examples/check_models.sh` | 列出当前 Key 可用模型 |
| `docs/TROUBLESHOOTING.md` | 401 / 403 / 429 / model_not_found / 流式中断等常见报错排查 |

## 快速开始

1. 先安装要使用的客户端，确认终端能找到 `claude` 或 `codex`。从你信任的网关获取仅供本次使用的受限 API Key。
2. 下载整个仓库，查看 `scripts/` 下相应入口及 `launch-gateway` 同名后缀脚本。在仓库根目录运行下列命令之一。不要把远程脚本管道传给 shell，也不要用 `source` 加载启动器。

```powershell
# PowerShell，二选一
./scripts/setup-claude-code.ps1
./scripts/setup-codex.ps1
```

```bash
# Bash，二选一
bash scripts/setup-claude-code.sh
bash scripts/setup-codex.sh
```

3. 核对终端显示的网关。使用自定义地址时需要输入 `YES` 才继续。只在隐藏输入提示中粘贴密钥，不要把它放入命令、聊天、工单或截图。启动器会直接运行所选客户端；关闭后，下次需重新运行。

### 自定义网关

只支持 HTTPS 主机和可选端口；Claude Code 使用根地址，Codex 使用以 `/v1` 结尾的地址。不能带用户名、查询参数或片段。Bash 读取 `BASE_URL` 和 Codex 的 `MODEL`；PowerShell 使用 `-BaseUrl` 和 `-Model`。下面的保留示例域名须换成实际受信任的服务：

```bash
BASE_URL=https://gateway.example/v1 MODEL=your-model bash scripts/setup-codex.sh
```

```powershell
./scripts/setup-claude-code.ps1 -BaseUrl https://gateway.example
```

### 凭据的存储与传输

- 启动器不请求模型列表、不写入启动文件、用户级环境变量或 `~/.codex/config.toml`。Bash 在独立进程中启动客户端；PowerShell 在调用期间临时设置进程环境，返回后恢复。Claude Code 使用 `ANTHROPIC_AUTH_TOKEN`，Codex 的临时 provider 使用 `WISHTOAPP_API_KEY`。密钥不会作为启动器传给客户端的命令行参数。
- **客户端联网时会把凭据发给配置的网关进行鉴权**，网关也会收到发给它的请求内容。进程环境不是加密保险箱，子进程可能继承它。只使用可信的客户端、扩展及网关；客户端自身的存储、日志和联网行为不受启动器控制。
- `examples/` 是独立的联网示例，不继承已经退出的启动器环境。列模型也会发鉴权请求，生成示例可能产生费用。请勿在共享环境用命令行传入真实密钥。仅做预算时使用上方离线计算器即可。
- **从旧版迁移**：新启动器不自动改旧文件。请先用可信文本编辑器检查 `~/.bashrc`、`~/.zshrc`，只移除旧版新增的导出行；Windows 检查用户级环境变量。确认旧版 Codex 配置及备份后按需恢复。撤销和更换曾明文保留的密钥，再打开新终端。不要将旧配置的内容发给任何人。

### 离线验证

在安装了 Python 3.9+、Bash 和 PowerShell 的环境运行 `python -B -m unittest discover -s tests -v`。测试使用临时目录、模拟客户端和虚构凭据，检查地址、模型名、取消操作、密钥不出现在参数和输出中，以及配置文件未变。缺少某个 shell 时会标记跳过对应测试。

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
