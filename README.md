# OpenIDEA Patches

面向 Apple Silicon 的非官方 OpenIDEA 构建。多个项目保持独立窗口，长期不用的项目只休眠 `java-analyzer`。窗口、文件和其他语言服务保持原状。

## 设置

在 **常规 → 内存 → 在后台窗口中休眠 java-analyzer** 调整。默认开启，240 分钟，可选 1–1440 分钟。关闭开关会恢复由该功能暂停的服务。无需重新编译。

也可以在 OpenIDEA 全局 `settings.toml` 已有的 `[general]` 下设置以下两项，避免重复添加同名段落。

```toml
[general]
idleJavaEnabled = true
idleJavaMinutes = 240
```

按独立项目窗口失去焦点的时间计时，每 15 秒检查一次。跳过远程项目、轻量编辑器、同一项目的多个视图、有未保存更改、对话框、打开终端、运行任务、调试或活跃代理的窗口。只暂停就绪的分析器。切回窗口时按需恢复，首次补全可能需要等待分析。手动停止的服务不会由本功能主动唤醒。原版的项目标签页休眠仍独立生效。

## 获取安装包

从 [Releases](../../releases) 下载 DMG 和 SHA256SUMS，在下载目录运行 `shasum -a 256 -c SHA256SUMS`。若仓库已配置固定签名证书 Secrets（`MACOS_CERT_P12_BASE64`、`MACOS_CERT_PASSWORD`、`MACOS_CERT_IDENTITY`），构建产物使用同一张自签名证书签名（否则回退为临时签名）；未经 Apple Developer ID 签名和公证，macOS 首次打开可能仍会提示。保留官方安装包，先备份设置并退出官方版。自定义版与官方版使用同一应用标识和用户数据，请勿同时运行。应用内更新源已绑定本仓库（`latest.json` 及自定义签名公钥），不会从官方通道自动覆盖补丁。需要回退时退出自定义版并打开官方版。

## 版本跟踪与验证

[GitHub Actions](../../actions) 每天 UTC 02:17 查询 [上游稳定版](https://github.com/l0ng-ai/openidea/releases/latest)，也可手动指定已发布的标签。仅在缺少对应构建时拉取上游提交，检查补丁，运行时间边界、配置及模拟语言服务测试，在 macOS ARM64 上编译并打包。任一环节失败都不发布。构建任务没有发布权限，独立发布任务只处理构建产物。GitHub 可能在公开仓库长期无活动后停用定时任务。

验收时可设置为 1 分钟，打开两个不同的本地 Java 项目，确认后台窗口的分析器暂停、切回后恢复、前台窗口不受影响。再检查未保存文件、调试、终端和手动停止的场景。恢复日常设置时改回 240 分钟。

补丁和构建脚本遵循 Apache-2.0，详见 [LICENSE](LICENSE)、[NOTICE](NOTICE)、[上游第三方声明](THIRD_PARTY_LICENSES.md) 和 [修改说明](NOTICE.custom)。
