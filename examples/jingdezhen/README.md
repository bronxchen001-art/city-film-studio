# 景德镇 · 一滴青花

[观看与下载](https://github.com/bronxchen001-art/city-film-studio/releases/tag/v1.0.0) · [分镜](创作资料/分镜与制作说明.md) · [提示词](创作资料/底稿与封面提示词.md) · [抖音文案](抖音发布/抖音文案.txt)

![完整分镜](创作资料/成片总览.jpg)

## 重放制作过程

使用具备 Metal 的 Mac、Swift 编译器、支持 VideoToolbox 的 FFmpeg、Node.js、Chrome 和带 NumPy 的 Python 3。仅观看成片可直接下载 MP4。

从仓库根目录运行以下命令。素材包包含原图、超分底稿、配乐、封面及文案，解压选项会保留已有文件。也可从上方版本页手动下载。

```bash
gh release download v1.0.0 -p jingdezhen-assets.zip
cd examples/jingdezhen
unzip -n ../../jingdezhen-assets.zip
cd 制作
npm install --ignore-scripts
bash intro.sh
bash main.sh
bash finish.sh
```

如 Chrome 未安装在标准目录，可设置 CHROME_PATH。请在独立工作副本渲染，同名输出会被替换。不同设备的字体、光照和编码可能有差异。片头的 GPT-6.3 模型选择及生成进度为剧情模拟，不代表实际模型调用。

- Make.swift 按文件名读取五张底稿，负责Metal 着色器调度和中英字幕。保留 01 到 05 编号，目录内不要额外放入 PNG。
- Porcelain.metal 实现料滴、洇染、两道拱线、窑火和旋转梅瓶。主片时间从 0 秒开始，叠加片头后加 6.5 秒。
- 配乐已随素材包提供。在制作目录运行 python3 porcelain.py 可重新合成并替换 WAV。
- 可选的 super.m 与 up.sh 保留底稿超分步骤，需要支持相应 API 的 macOS SDK 以及已就绪的本地模型。默认使用随包提供的 UHD 底稿即可。
- 片名字体为 Ma Shan Zheng 的本片字形子集，随附 [SIL OFL](制作/font-OFL.txt)。换城市时需要更换字形资源。
