# 交接说明：复刻写真系列 42 条批量生产（剩余 38 条）

> 你是接手这个批次的执行 Agent。下面是你需要的全部信息：在哪、做什么、怎么做、哪些坑已经踩过、什么情况必须停下来问人。
> 不要凭经验推测，所有命令、路径、判定标准都按本文执行。

---

## 0. 一句话目标

把 `提示词反推/给其他Agent-批量生图任务.md` 里 **TODO 清单剩下的 38 条**（R2-03 到 R2-40）逐条做成微信公众号文章 + 贴图，一条一篇，串行执行。

每条产出：**5 张正文图 + 1 张封面 + 微信源稿 md + 贴图文案 md**，全部过校验后才算完成。

---

## 1. 环境与路径

```bash
PROJECT=/Users/leo/Documents/awesome-image-prompt
SKILL_DIR=/Users/leo/.workbuddy/skills/wewrite-prompt-producer
WEWRITE_HOME=$HOME/.wewrite/accounts/老师你的图掉了
```

| 东西 | 位置 |
|---|---|
| 任务清单（唯一真源，含每条的提示词行号与原图路径） | `$PROJECT/提示词反推/给其他Agent-批量生图任务.md` |
| 本系列目录与状态 | `$PROJECT/复刻写真系列/目录.md` |
| 已完成样例（照着它抄结构，别抄文案） | `复刻写真系列/R1-01-…/`、`R2-01-…/` |
| 写作规范（写法/排版/标题/贴图/校验阈值） | `$SKILL_DIR/references/spec.md` |
| wewrite 对接协议（阶段 3 全流程） | `$SKILL_DIR/references/wewrite-integration.md` |
| 出图调度脚本 | `$SKILL_DIR/generate-images.sh`（主）/ `复刻写真系列/_tools/gen-fresh.sh`（降级） |

开始前先读 `$PROJECT/AGENTS.md` 和上面两个 references，**不要读** `exemplars/`、`corpus/`、`lessons/`、`playbook.md` 和同系列旧文正文。

---

## 2. 当前进度（2026-12-01）

已完成 4 条，**都已发布到公众号草稿箱**：

| 编号 | 标题 | 模板×风格×人称 | 状态 |
|---|---|---|---|
| R1-01 | 树荫挪到台阶上，她就坐下了 | O×3×第二人称 | ✅ 已发 |
| R1-02 | 醒了先别动，太阳正好落你脸上 | Q×1×第一人称 | ✅ 已发 |
| R2-01 | 把北京压成一张邮票，还怪好看的 | F×2×第三人称 | ✅ 已发 |
| R2-02 | 这条江两边，像隔了一百年 | R×5×第二人称 | ✅ 已发 |

**剩余 38 条：R2-03 → R2-40**，清单里仍是 `- [ ]`。

---

## 3. 单条标准作业流程（SOP）

### 3.1 取任务

打开清单，找到第一条 `- [ ]` 的记录：

```
- [ ] **R2-03** 粉底棚拍黑蝴蝶结套装 — 提示词 `.../results/03-….md:28` ｜ 原图 `/Users/leo/Downloads/IMG_8685.JPG`
```

- `xxx.md:28` = 打开该 md 取**第 28 行**（1-based），那一整行就是完整提示词。
- **原样使用，不总结、不改写、不增删关键词**。
- 再看一眼原图：人物特征、光线方向、构图、配色要和提示词对得上。原图只用来核对，**不垫图**。

读取方式（别手抄，防转写错）：

```bash
awk 'NR==28' "提示词反推/…/results/03-xxx.md"
```

### 3.2 随机选型（必做，不许沿用上期）

从最近 3 篇的 `run-state.json` 收集 7 个维度，传给脚本：

```bash
bash "$SKILL_DIR/pick-template.sh" "$T" "$S" "$V" "$O" "$C" "$R" "$I"
# 依次：template / style / voice / opening / closing / rhythm / image_text_theme
# 逗号分隔，如 "R,F,Q" "5,2,1"；无历史传 ""
```

返回 7 个维度，**全部写进本期 run-state.json**。漏记一项，下一期的轮换就失效。

- 模板 A-R 决定结构骨架，风格 1-5 决定小节标记形式，两者都必须每期变。
- 标题方向四选一轮换（调侃 / 女友口吻 / 景色人文 / 日常交流），排除最近 3 篇的 `title_style`。
- 标题是钩子不是教学摘要：**不得**出现「差在哪」「看完就知道」「该补哪句」「为什么你的」「测了 N 种」，**不得**把「提示词 / Prompt / 生成方法 / 这套写法」写进标题。长度 12-38 字。

### 3.3 建目录与 prompts.json

目录命名：`复刻写真系列/{编号}-{短标题}/`，md 同名。

`prompts.json` = **5 条 body + 1 条 cover，没有 banner**（四宫格已废弃，正文不需要顶部引导图）。

结构规则：

1. **body 1 = 原提示词逐字全文**，并标 `"final": true`（正文只展示这一份）。
2. **body 2-5 = 同一套衣服/同一套版式，只换动作与场景**：
   - 做法：用字符串替换，只替换提示词里那段「姿势 + 机位/场景」的句子，其余一个字不动。
   - 人像类追加收口句：`，面部肤色白皙干净、整体均匀通透，只保留极轻微、极细小的自然质感，脸上没有任何斑点、黑斑、痣、色素沉着、局部暗块，发丝不在脸上投下硬影，画面只出现她一人，不出现其他人的头发、头部、手臂、手、肩膀或任何局部，手部结构正常。无黑斑、无痣、无肤色不均、无局部暗块、无面部硬阴影、无手部畸形、无第二个人物。`
   - 海报/插画类不写肤色，但要锁住版式：齿孔、边框、标题位、邮戳、配色、印刷质感全部沿用母版。
3. **cover**：2.35:1 横构图，左侧留文字区，含：
   - 主文案（情景化钩子，**不带系列名**）
   - 副文案 `{编号} ｜ {标题}`
   - 右上角署名 `老师 你的图掉了`（**必须出现**）
   - 结尾加 `【文字排版-必须完整保留，不得省略或简化任何一项】…【文字排版结束】` 包裹整段排版指令，否则模型会漏字。

写 prompts.json 用 python 脚本生成，别手写 JSON（中文引号和逗号极易错）。

### 3.4 出图

```bash
bash "$SKILL_DIR/generate-images.sh" \
  "$PROJECT/复刻写真系列/{编号}-{短标题}" "{小写编号如 r203}" doubao "Seedream 5.5"
```

- 平台固定 `doubao`，模型 `Seedream 5.5`，Node 20 已由脚本内置。
- **同一篇文章的所有图复用同一个标签页**（脚本用 `parentJobId` 链实现），不要干预。6 张正常 9-15 分钟。
- 出完**必须逐张打开看**：比例、人物一致性、服装、场景、无文字水印、脸上无黑斑、手不畸形。不合格的单张重出。

**两个已知故障与处理：**

| 现象 | 处理 |
|---|---|
| 首次提交返回「当前没有直接生成图片的工具能力 / 没有可用的图像生成工具」 | 豆包侧偶发拒绝，与提示词无关。脚本已内置 2 次 retry；若连续 4 次都拒，等 10-15 分钟再续跑，**不要**改扩展代码 |
| 某张图只有 288×384 且带「豆包 AI 生成」水印 | 是抓到了上一张的缩略图（同标签页复用回归）。改用 `复刻写真系列/_tools/gen-fresh.sh <dir> <前缀> <起> <止>`（一图一干净 tab，含尺寸校验与 4 次重试），该张单独出 |
| 海报类图上冒出真实城市名或整段英文 | 在该条 prompt 末尾追加「画面上只出现中文，文字为虚构中文地名，不出现任何英文字母，不出现真实城市名、真实年份与真实邮编」，再单独重出这一张 |

### 3.5 写稿（wewrite）

所有 wewrite 命令都必须带两个前缀，缺一个就报错：

```bash
env -u PYTHONPATH WEWRITE_HOME="$HOME/.wewrite/accounts/老师你的图掉了" wewrite …
```

`env -u PYTHONPATH` 是绕开沙箱 shim 的 `mkdir EEXIST`；`WEWRITE_HOME` 不加会把稿子写进另一个公众号的状态目录。

```bash
env -u PYTHONPATH WEWRITE_HOME="$WEWRITE_HOME" wewrite run start \
  --topic "{编号}｜{标题}｜复刻写真系列" --mode draft --visual-mode none
# 记下 run_id
env -u PYTHONPATH WEWRITE_HOME="$WEWRITE_HOME" wewrite run update --patch \
  '{"flags":{"skip_publish":true,"skip_image_gen":true,"use_writer_model":false,"needs_onboard":false}}'
env -u PYTHONPATH WEWRITE_HOME="$WEWRITE_HOME" wewrite run step topic completed
```

然后手写 `$RUN_DIR/brief.yaml` 与 `claims.yaml`（模板见 `references/wewrite-integration.md` 3.3，字段必须齐，否则审稿会 blocked），再写 `$RUN_DIR/draft.md`。

**draft.md 硬规则：**

- 一个 H1 + 五个小节，小节数 = body 图数。
- 内容配比：**生活情景 ≈30% + 提示词分享 ≈70%**。生活情景用情侣/围观者的短对话，不写大段景物。
- 第 1 节写 `{{PROMPT_FINAL}}` **裸占位符**——**不要自己包浅绿 div**，装配脚本会包；自己包会变成嵌套 div。
- 第 2-5 节写浅米色差量 div，格式固定：

```html
<div style="background:#faf7f1; border-left: 3px solid #d9c9ae; padding: 12px 16px; border-radius: 4px; margin: 8px 0; font-size: 15px; line-height: 1.8; color: #333;">
改这一句，其余全部沿用母版：<br>
“{与 prompts.json 逐字一致的替换句}”
</div>
```

- 图片占位符：`{{IMAGE_1}}` … `{{IMAGE_5}}`。
- **禁止**专业拆解骨架：分层递进（第一层/第二层）、版本对比（普通写法/优化版/进阶版）、差异质问（差在哪）、变量实验（变量说明/核心变量/固定不变）、总结定论（最适合/首选/不建议用）、参数对照表。
- **禁止**编造亲历、读者来信、具体时间地点；禁止「研究显示」式来源；禁止收藏/关注/点赞引导句。
- 避开 `spec.md`「文本指纹约束」的 AI 指纹词；段落长短要有 ≥2 倍差；句长要有伸缩。

写完先自检同质化（把 draft 复制进文章目录再跑，否则跨篇检测会跳过）：

```bash
cp "$RUN_DIR/draft.md" "$ART/.draft-check.md"
node "$SKILL_DIR/validate-article.mjs" "$ART/.draft-check.md" "$ART/prompts.json" --json \
  | python3 -c "import json,sys;[print(('OK' if r['ok'] else 'XX'),r['name'],r['detail'][:90]) for r in json.load(sys.stdin)['results'] if r['group']=='homogeneity']"
rm -f "$ART/.draft-check.md"
```

### 3.6 审稿与封存

把改定稿写进 `$RUN_DIR/article.md`，写 `review-report.json`，然后：

```bash
wewrite run step write completed
wewrite run step review completed
wewrite run update --patch '{"editorial":{"decision":"pass","pass_number":1,"publishable":true}}'
wewrite run finish
```

（命令同样带 `env -u PYTHONPATH WEWRITE_HOME=…` 前缀。）审稿 3 轮不过就走 `pass_with_notes` 降级，别卡住流水线，但要在 run-state 里记 `degraded: true`。

### 3.7 装配 + 校验

**往期回顾要排除自己，并且固定取 3 条**——这一步不做，校验的第 15 项会假失败：

```bash
node "$SKILL_DIR/get-latest-local-articles.mjs" "$PROJECT" 8 > /tmp/past.json
python3 -c "
import json;arts=[a['title'] for a in json.load(open('/tmp/past.json'))['articles']]
keep=[t for t in arts if t!='{本篇标题}'][:3]
open('/tmp/past.txt','w').write('\n'.join(keep));print(keep)"
```

```bash
node "$SKILL_DIR/assemble-article.mjs" \
  --article "$RUN_DIR/article.md" --prompts "$ART/prompts.json" \
  --title "{微信标题}" --out "$ART/{编号}-{短标题}.md" \
  --past /tmp/past.txt --outro "{一句互动句}" \
  --tags "#GPTImage2 #千问 #豆包 #生图提示词 #Prompt #复刻写真 #{主题标签}"
```

```bash
node "$SKILL_DIR/validate-article.mjs" "$ART/{编号}-{短标题}.md" "$ART/prompts.json"
```

**必须全绿才算完成。** 任何一项红：
- 同质化项（AI 指纹 / 节奏 / 跨篇重复 / 教学型标题 / 拆解骨架）→ 回 3.5 改初稿，**不许**手改装配产物凑检测。
- 格式项（图数量 / 浅绿 div / 占位符 / 标签行）→ 检查 draft 是否多包了 div、占位符是否写错。

### 3.8 封面说明、贴图、状态

- `封面.md`：封面提示词 + 封面文案（主/副/署名）+ `![](image-06.png)`。
- `image-text.md`：frontmatter（title/author/topics）+ 正文 80-160 字 + `回一句「{关键词}」，提示词发你。` + 6-8 个标签 + 六行图片引用。
  - 标题 ≤20 字，是钩子不是画面说明；**禁用**「这组/这组图/不得不说/真的/谁懂」当句首，句首两字不得与最近 3 期重复。
  - 必须有题眼，禁止景物清单与动作流水。
  - 贴图角度用 `pick-template.sh` 第 7 维度的结果（感叹夸图/提问定义/对话截取/心理侧写/情绪抒发/瞬间钩子），不要临时另想。
- `run-state.json`：7 个维度 + `recent_*` + `wewrite.run_id` + 图片平台/模型 + 标题与 `title_style` + `image_text_theme`。

### 3.9 收尾

1. 清单里把该条 `- [ ]` 改成 `- [x]`；失败的保留 `[ ]` 并在「产物记录」里写清原因，**不许跳过不记**。
2. `复刻写真系列/目录.md` 该行改为 `是` 并挂文章链接。
3. 删临时文件：`job-*.json`、`image-job-*.json`、`job-result-*.json`、`.res-*.json`。

---

## 4. 发布（需授权，默认不做）

**发布到公众号必须拿到用户本轮明确授权**，没授权就不要跑。

```bash
cd "$ART"
PATH=/Users/leo:$PATH /Users/leo/bun /Users/leo/.codex/skills/baoyu-post-to-wechat/scripts/wechat-api.ts \
  "{编号}-{短标题}.md" --theme simple --cover "image-06.png" \
  --title "{微信标题}" --summary "{摘要}" --author "老师 你的图掉了"

# 贴图（同一套图的朋友圈图文）
PATH=/Users/leo:$PATH /Users/leo/bun /Users/leo/.codex/skills/baoyu-post-to-wechat/scripts/wechat-api.ts \
  "image-text.md" --type newspic --theme simple --cover "image-06.png" \
  --title "{贴图标题}" --author "老师 你的图掉了"
```

- 文章走默认 `--type news`，贴图必须 `--type newspic`。
- 返回 `success: true` 后把 `media_id` 写进 run-state（`article_media_id` / `image_text_media_id`）。
- 群发做不了也不要尝试：一次只能群发一篇，交给用户在后台点。
- `run-state.json` 与 `提示词反推/` 都在 `.gitignore` 里，发布记录与清单进度只存在本地，不会进版本库——交接时以本地文件为准。
- 若返回 `40164 invalid ip`，把出口 IP 告诉用户去加白名单，加完重跑同一条命令即可。

---

## 5. 内容边界（红线）

- 女性人像一律 **冷白皮 / 白皙干净**，肤色整体均匀、无黑斑痣块、发丝不在脸上投硬影。
- 场景**不要默认晨间起床**，按提示词判断：森林、海边、车内、棚拍、樱花、瑜伽、古风、城市街景……
- 每篇的写法必须不同（模板/风格/人称/开头/结尾/节奏/贴图角度七项都换），**不许**让 38 篇读起来像一支笔。
- 人像提示词必须写明年龄段、外形、气质、服饰；避免幼态化、夸张性感、文字水印 Logo、畸形手部。
- 不涉及政治敏感、宗教、色情、赌博、未成年性化内容。

---

## 6. 停下来问人的三个时刻

1. 同一篇连续 6 次重试仍出不来图（豆包限流或扩展异常）；
2. 提示词本身与内容边界冲突（如要求未成年感、暴露），需要改写而不是照抄；
3. 用户没给发布授权，却要求「发出去」。

其余情况自己判断，不要为小事打断。

---

## 7. 交付格式（每条完成后回一行）

```
✅ {编号} {标题}｜图 6/6｜校验全绿｜{模板}×{风格}×{人称}｜目录 `复刻写真系列/{编号}-{短标题}/`
```

失败的写：

```
❌ {编号} 失败：{原因}｜已保留 [ ]，产物在 `…/`（已出图 N/6）
```
