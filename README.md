# City Film Studio · 城市文旅短片工作室

从一件当地物件出发，给观众一条可以追随的视觉线索。首部示例《景德镇 · 一滴青花》让笔尖的一滴料显出瑶里，让桥洞的弧线接上御窑，最后把山水收回一只旋转的梅瓶。

**[下载作品和 Skill](https://github.com/bronxchen001-art/city-film-studio/releases/tag/v1.0.0)**　·　[Skill 入口](skills/city-film-studio/SKILL.md)　·　[分镜方法](skills/city-film-studio/references/shot-design.md)　·　[景德镇工程](examples/jingdezhen/README.md)

![景德镇 · 一滴青花，分镜总览](examples/jingdezhen/创作资料/成片总览.jpg)

## 作品与下载

| 文件 | 用途 |
| --- | --- |
| [1080p 预览](https://github.com/bronxchen001-art/city-film-studio/releases/download/v1.0.0/jingdezhen-preview-1080p.mp4) | 19.5 秒含开场 |
| [4K 完整版](https://github.com/bronxchen001-art/city-film-studio/releases/download/v1.0.0/jingdezhen-full-4k.mp4) | 模拟界面 6.5 秒加正片 13 秒，30 fps |
| [4K 独立正片](https://github.com/bronxchen001-art/city-film-studio/releases/download/v1.0.0/jingdezhen-film-4k.mp4) | 从笔尖落墨开始，390 帧 |
| [抖音竖版封面](examples/jingdezhen/抖音发布/景德镇_GPT-6.3_抖音封面.jpg) · [文案](examples/jingdezhen/抖音发布/抖音文案.txt) | 1080 × 1920、标题、正文、5 个话题 |
| [创作素材](https://github.com/bronxchen001-art/city-film-studio/releases/download/v1.0.0/jingdezhen-assets.zip) | 5 张原图和对应 4K 底稿、分镜、提示词、配乐与封面文案 |
| [独立 Skill](https://github.com/bronxchen001-art/city-film-studio/releases/download/v1.0.0/city-film-studio.zip) | 工作流、案例与视频验收脚本 |

画面使用 AI 生成底稿、超分、局部粒子与三维建模合成，配乐和音效由程序生成。GPT-6.3 是片中模拟界面及系列封面上的文案。建筑和制瓷过程经过艺术化处理。

## 在 Codex 中使用

将独立包解压到 Codex 的 skills 目录，或从克隆后的仓库根目录安装。下方命令会跳过已有的同名目录。

```bash
dest="${CODEX_HOME:-$HOME/.codex}/skills"
mkdir -p "$dest"
test -e "$dest/city-film-studio" || cp -R skills/city-film-studio "$dest/"
```

打开新对话，按需使用以下提示。

> 用 $city-film-studio 做一支苏州短片。让一根绣线绕成月洞门，穿过门后看见园林，最后收回绣绷里。延续 6.5 秒开场、13 秒正片和双语字幕，给我竖版封面与发布文案。

> 用 $city-film-studio 只做这部成片的封面、标题、正文和 5 个话题。核对正文提到的镜头时间。

Skill 提供制作决策与验收方法。每座城市需要自己的底稿、动作和渲染实现。若要复现现有成片，请按[景德镇工程说明](examples/jingdezhen/README.md)操作。

## 检查导出文件

安装 Python 3、FFmpeg 及 ffprobe 后，在电影文件所在路径运行，按实际位置调整脚本路径。脚本核对尺寸、帧率、帧数和音视频时长，可输出 20 帧总览供人工检查。

```bash
python3 skills/city-film-studio/scripts/check_film.py jingdezhen-full-4k.mp4 --seconds 19.5 --sheet review.jpg
```
