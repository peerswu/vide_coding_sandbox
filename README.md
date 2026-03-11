# Vide Coding Environment

这是一个快速创建 Vide Coding 沙箱开发环境的的项目。目前支持：

1. claude
2. codex

## 快速开始

### 1. 环境要求

- Python 3.x
- Docker
- Docker Compose

### 2. 使用方法

#### 生成开发环境

```bash
# 运行发布脚本（在项目根目录执行）
python3 publish.py <项目名称> [--provider <provider类型>]

# 示例1：创建名为my_project的Claude项目（默认provider为claude）
python3 publish.py my_project

# 示例2：创建名为my_codex的Codex项目
python3 publish.py my_codex --provider codex

# 示例3：明确指定provider为claude
python3 publish.py my_claude_project --provider claude
```

**注意：**
- 项目名称只能包含英文字母和下划线
- provider类型可选值为：`claude`（默认）或 `codex`
- 生成的项目将保存在 `target/<项目名>` 目录下