# 扫描图片合并为 PDF（img2pdf）

将 `imgs` 下某一子文件夹内的 JPG/JPEG 按文件名顺序合并为 **单份 PDF**。针对 **尺寸略有差异的扫描件**，输出时会把每页统一为 **A4 竖版**（默认 200 DPI）：图片等比缩放、居中，不足区域为白边。

## 目录约定

| 路径 | 说明 |
|------|------|
| `imgs/` | 每个**子文件夹**对应一次批次或主题；其内放待合并的图片 |
| `output/` | 生成的 PDF 输出目录，文件名为所选子文件夹名 + `.pdf` |
| `src/convert.py` | Python 转换逻辑 |
| `convert.ps1` | 入口：列出子文件夹供选择，并调用 conda 环境 `Doc` 中的 Python |

示例（项目中请按需改名，避免使用真实单位/学校全称作文件夹名）：

```text
imgs/
  2026-05-13-批次示例/
    page_001.jpg
    page_002.jpg
```

## 环境要求

- Windows PowerShell 5.1+（或兼容的 PowerShell）
- [Anaconda](https://www.anaconda.com/) / [Miniconda](https://docs.conda.io/en/latest/miniconda.html)（`conda` 在 PATH 中，或在本机已 `conda init powershell` 的终端里运行）
- 名为 **`Doc`** 的 conda 环境，且已安装 **Pillow**：

```text
conda run -n Doc pip install Pillow
```

## 使用方法

在项目根目录执行：

```powershell
.\convert.ps1
```

按提示输入子文件夹序号即可。PDF 会写入 `output/`。

也可直接调用 Python（需自行激活 `Doc` 或等价环境）：

```text
conda run -n Doc python src/convert.py --input-dir "绝对或相对路径\某子文件夹" --output "output\名称.pdf"
```

## PowerShell 脚本编码说明

`convert.ps1` 需保存为 **带 BOM 的 UTF-8**。若在编辑器中另存为「无 BOM 的 UTF-8」，在 **Windows PowerShell 5.1** 下中文提示可能乱码并导致**解析失败**。若遇此类问题，请改回 UTF-8 BOM，或换用 **PowerShell 7+**（对无 BOM UTF-8 更友好）。

## 故障排除

- **提示找不到 conda**：在「Anaconda Prompt」或已初始化 conda 的终端中运行；或执行 `conda init powershell` 后新开终端。
- **执行策略限制**：当前用户可临时放开，例如：`Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`
- **转换失败 / 缺少 Pillow**：在 `Doc` 环境中执行 `pip install Pillow`。

## 许可与隐私

请勿将含个人或单位敏感信息的原始扫描件随仓库公开提交。`.gitignore` 会忽略 `imgs/` 与 `output/` **内部的文件与子目录**，但目录本身通过 `.gitkeep` 留在仓库里，克隆后仍有同名空目录可用。
