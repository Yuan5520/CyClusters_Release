# 箫韶·编钟 Windows 客户端

**v2.0.0-rc.3 · 邀请试用版**　[下载安装包](https://github.com/Yuan5520/CyClusters_Release/releases/download/v2.0.0-rc.3/CyClustersSetup.exe)

使用 64 位 Windows 10 或 11。安装包自带运行环境，按当前 Windows 用户安装，含桌面应用和 `cyc` 命令行。已在 x64 设备上验证，ARM64 包待实机验证。连接集群需要管理员分配账号或邀请，并能访问相应站点。

## PowerShell 一行安装

如果管理员给了你「安装并连接」命令，直接使用那一行，站点会自动填入。只有完整邀请或单独的站点连接信息时，复制下面整行到 PowerShell。更新前先退出已打开的编钟窗口。

```powershell
$p=Join-Path $env:TEMP ('CyClusters-'+[guid]::NewGuid()+'.exe'); Invoke-WebRequest -UseBasicParsing 'https://github.com/Yuan5520/CyClusters_Release/releases/download/v2.0.0-rc.3/CyClustersSetup.exe' -OutFile $p; if ((Get-FileHash $p -Algorithm SHA256).Hash -ne '142A158CE9CD69DEDF5E6462C5020FE062203607B545C5A8EAF8CA5D9E2BC946') {throw 'SHA256 mismatch'}; Start-Process -FilePath $p
```

命令会下载固定版本，核对 SHA-256 后启动安装。本站安装包尚未进行代码签名。若校验失败，停止安装并联系管理员。也可保存本仓库的 [Install.ps1](Install.ps1)，检查内容后在允许本地脚本的环境运行 `.\Install.ps1`。选项 `-NoLaunch` 只安装。新开 PowerShell 可执行 `cyc --help`。

## 第一次使用

1. **账号登录**适用于已有账号。首次连接时按提示粘贴管理员给出的站点信息，再输入用户名和密码。以后会记住站点，无需邀请码。
2. **邀请码注册**适用于首次开户。粘贴完整邀请，已连接站点则可填短邀请码。验证通过后按提示设置用户名与密码，创建成功自动登录。
3. 新电脑需要独立审批。把页面显示的设备编号告诉管理员，获批后页面会自动刷新。在公共电脑离开前请退出账号。
4. 点击「提交 3 条示例」试跑。完成后从传输记录打开结果目录，查看各任务的 `answer.json`。三组求和应为 55、5050、500500。
5. 在「发布任务」选择 Python 或 Shell 脚本，按需添加输入文件。程序在 Linux 环境执行，请把结果写入环境变量 `CYC_OUT` 指向的目录。断线后在传输记录查看重试，避免重复提交。
6. 换电脑可用原账号登录。新设备获批后，从「历史」找到自己的任务，在结果可用时点「取回结果」。自动接收优先回到原提交电脑。

## 电脑登记与管理

普通成员只看到本人任务、历史和用量。贡献算力是独立申请，需要管理员核验。已登记的计算机无需重复申请。登录会发送设备名称、系统及本站专用的硬件摘要，用于区分设备、识别已有节点。硬件原始编号保留在本机。

启用统一 HTTPS 接入的站点，管理员和成员使用同一条安装命令，可从不同网络登录，无需安装 Tailscale。新电脑首次使用仍需审批。管理员获批后可管理机器、会话、队列、用户和设备审批。公开仓库仅提供安装文件与说明。请勿在公开渠道发布邀请、站点连接信息、日志中的个人资料或任务文件。

## 卸载与核验

在应用内退出账户，关闭窗口，再从 Windows 设置的「已安装的应用」中卸载编钟。已下载的结果、设备编号和待送任务保留。共享电脑应由管理员按本单位的资料管理流程清理。

`CyClustersSetup.exe` 的 SHA-256 为 `142a158ce9cd69dedf5e6462c5020fe062203607b545c5a8eaf8ca5d9e2bc946`。
