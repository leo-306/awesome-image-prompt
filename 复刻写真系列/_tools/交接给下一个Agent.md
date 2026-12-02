# 交接说明：复刻写真系列 42 条批量生产（剩 21 条）

> 你是接手这个批次的执行 Agent。下面是你需要的全部信息：在哪、做什么、怎么做、哪些坑已经踩过、什么情况必须停下来问人。
> 不要凭经验推测，所有命令、路径、判定标准都按本文执行。

---

## 0. 一句话目标

把 `提示词反推/给其他Agent-批量生图任务.md` 里 **TODO 清单剩下的 21 条**（R2-20 → R2-40）逐条做成微信公众号文章 + 贴图，一条一篇，串行执行。

每条产出：**5 张正文图 + 1 张封面 + 微信源稿 md + 贴图文案 md**，全部过校验、发到草稿箱、代码提交推送后才算完成。

---

## 1. 用户硬约束（逐条照做，不许改）

这一节是账号主人明确提出的要求，优先于任何模板、任何历史习惯。冲突时以本节为准。

### 1.1 关于提示词

1. **提示词原样使用**：`xxx.md:28` 表示打开该 md 取第 28 行（1-based），那一整行就是完整提示词。**不总结、不改写、不增删关键词**。
2. **一篇文章只泛化动作，不改人**：同一篇的五张图，人物、服装、场景、光线必须一致，**只换姿势 / 姿态 / 动作 / 机位**。
3. **原图是参考**：出图前先打开原图看一眼，确认人物特征、光线方向、构图、配色与提示词对得上。
   理想做法是拿去垫图（图生图）；当前 `auto-chat` 链路是文生图，实际做法是**用原图逐项核对后再出图**。若链路支持垫图，优先垫图。

### 1.2 关于图

4. **每篇 5 张正文图 + 1 张封面，不要四宫格，不要 banner**。
5. 若某条的原始提示词本身是"2×2 四宫格拼贴"，**必须改写成单张**：把"四宫格 / 格线 / 四格共用 / 四格机位各异"这些描述删掉或替换，再把原来四格的动作拆成四张独立图，另加一张补足五张。
6. **同一篇文章的所有图复用同一个标签页**（脚本用 `parentJobId` 链实现）。这是用户明确要求的，不要改成"一图一标签页"。
7. **女性一律冷白皮**：每条 body 与 cover 的提示词都要写
   `肤色为冷白皮，瓷白偏冷调，皮肤通透带一点空气感、整体均匀，不受环境光影响变成暖黄或蜡黄`。
   暖光/夕阳场景也一样写，追加"即使在暖金逆光下也不泛橙黄"。
8. **必须逐张检查四肢**（用户点名要求）：手指数量与形态、有无多指/并指/断指、有无多余手臂或腿、赤足时脚趾数量与足背结构、道具数量（一枝花不能变一瓶花）。
   不合格的单张重出，不许带着畸形图往下走。

### 1.3 关于文

9. **文章不参考模板，任意发挥**。七个维度仍然每期随机（见 4.2），但**不要照着模板骨架填**——把七维当成"这一期的口吻参数"，不是"这一期的结构图纸"。
10. **每篇写法必须不一样**：人称、开头、结尾、节奏、句式、小节形式都要换。不许 21 篇读起来像一支笔。
11. **标题不许一个味道、一种格式**。轮换使用：名词并列 / 反问 / 文艺短句 / 破折号断句 / 拟人陈述 / 细节钩子 / 意象陈述 / 场景句 / 动作+因果 / 对举短句。
    **偶尔可以上一点高大上的文案**（意象化、留白感），不要每篇都是"教你怎么拍"。
    标题 12-38 字；不写生图、提示词、Prompt、写法、差在哪、测了 N 种。
12. **场景按提示词判断，不要默认晨间起床**。森林、海边、车内、棚拍、樱花、瑜伽、古风、城市街景各有各的光。
    正文可以写景色、写心理活动、写两三句趣味对话，但**不许编造亲历**（"我上周三去了""摊主跟我说"）。
13. **贴图必须有题眼**：写情绪、心理或一句暧昧对话，禁止景物清单与动作流水。标题 ≤20 字，句首两字不得与最近 3 期重复。

### 1.4 关于交付

14. **每条完成后：发布公众号文章 + 发布贴图**（都进草稿箱），**提交代码并 push**。
15. **一次只处理一条**。出图后把清单里该条的 `[ ]` 改成 `[x]` 再进下一条；失败的保留 `[ ]` 并写清原因，**不许跳过不记**。
16. **用子 agent 串行跑**，不要并行开多批。并行会让生图插件找不到图（本项目实测）。

---

## 2. 环境与路径

```bash
PROJECT=/Users/leo/Documents/awesome-image-prompt
SKILL_DIR=/Users/leo/.workbuddy/skills/wewrite-prompt-producer
WEWRITE_HOME=$HOME/.wewrite/accounts/老师你的图掉了
```

| 东西 | 位置 |
|---|---|
| 任务清单（唯一真源，含每条的提示词行号与原图路径） | `$PROJECT/提示词反推/给其他Agent-批量生图任务.md` |
| 本系列目录与状态 | `$PROJECT/复刻写真系列/目录.md` |
| 已完成样例（照着抄结构，别抄文案） | `复刻写真系列/R2-17-…/`、`R2-18-…/`、`R2-19-…/` |
| 写作规范（写法/排版/标题/贴图/校验阈值） | `$SKILL_DIR/references/spec.md` |
| wewrite 对接协议（阶段 3 全流程） | `$SKILL_DIR/references/wewrite-integration.md` |
| 出图调度脚本 | `$SKILL_DIR/generate-images.sh`（主）/ `复刻写真系列/_tools/gen-fresh.sh`（降级） |

开始前先读 `$PROJECT/AGENTS.md` 和上面两个 references。**不要读** `exemplars/`、`corpus/`、`lessons/`、`playbook.md` 和同系列旧文正文——会把这一期拖回上一期的语感。

---

## 3. 当前进度（2026-12-02）

已完成 **21 条**，全部已生成、已校验、**已发布到公众号草稿箱**：

| 编号 | 标题 |
|---|---|
| R1-01 | 树荫挪到台阶上，她就坐下了 |
| R1-02 | 醒了先别动，太阳正好落你脸上 |
| R2-01 | 把北京压成一张邮票，还怪好看的 |
| R2-02 | 这条江两边，像隔了一百年 |
| R2-03 → R2-09 | 粉底棚拍、海风条纹、夜色、米色等（见 `目录.md`） |
| R2-10 | 三页书，四十分钟，一整个下午 |
| R2-11 | 谁规定一个下午一定要有用？ |
| R2-12 | 一张纸上的春天，比春天还轻 |
| R2-13 | 她把花举过头顶——天就低了 |
| R2-14 | 她只管翻页，光替她收拾房间 |
| R2-15 | 她的领口，总是滑到一半就停住 |
| R2-16 | 一树花压下来，她连眼皮都没抬 |
| R2-17 | 两只手，一只往上，一只别动 |
| R2-18 | 站直那一下，裙子才开始往下垂 |
| R2-19 | 海那么大，她只回头看了一眼 |

**剩余 21 条：R2-20 → R2-40**，清单里仍是 `- [ ]`。下一条是 **R2-20 蓝外套仰拍**。

最近 3 篇的七维（用于轮换避重）：

| 编号 | 风格 | 人称 | 开头 | 结尾 | 节奏 | 贴图角度 | 标题形态 |
|---|---|---|---|---|---|---|---|
| R2-17 | 极简流 | 第一人称 | 现象罗列 | 一句判断 | 长短交替 | 瞬间钩子 | 对举短句 |
| R2-18 | 卡片问答流 | 第三人称 | 失败自述 | 反方提醒 | 短句密集 | 情绪抒发 | 动作+因果 |
| R2-19 | 实验报告流（短段） | 第二人称 | 场景白描 | 行动清单 | 长短交替 | 心理侧写 | 场景句 |

---

## 4. 单条标准作业流程（SOP）

### 4.1 取任务

```bash
grep -E '^- \[ \]' "$PROJECT/提示词反推/给其他Agent-批量生图任务.md" | head -1
```

格式：

```
- [ ] **R2-20** 蓝外套仰拍 — 提示词 `.../results/20-….md:28` ｜ 原图 `/Users/leo/Downloads/IMG_8705.JPG`
```

读取提示词（别手抄，防转写错）：

```bash
awk 'NR==28' "提示词反推/…/results/20-xxx.md"
```

然后打开原图看一眼，核对人物、光位、构图、配色。

### 4.2 随机选型（必做，不许沿用上期）

```bash
bash "$SKILL_DIR/pick-template.sh" "$T" "$S" "$V" "$O" "$C" "$R" "$I"
# 依次：template / style / voice / opening / closing / rhythm / image_text_theme
# 逗号分隔，如 "R,F,Q" "5,2,1"；无历史传 ""
```

返回 7 个维度，**全部写进本期 run-state.json**。若连抽两次拿到完全相同的组合，再抽一次，但不要手选。

七维只用来定"这一期的口吻参数"（见约束 9），不用于套结构骨架。

### 4.3 建目录与 prompts.json

目录命名：`复刻写真系列/{编号}-{短标题}/`，md 同名。

`prompts.json` = **5 条 body + 1 条 cover，没有 banner，没有四宫格**。

1. **body 1 = 原提示词逐字全文**，标 `"final": true`（正文只展示这一份）。
2. **body 2-5 = 同一套衣服 / 同一套版式，只换动作与机位**：
   - 用字符串替换，只替换提示词里那段"姿势 + 机位/场景"的句子，其余一个字不动。
   - 每条末尾追加收口句（手 / 腿 / 单人）：

     ```
     。手部五指结构完整、数量正确、关节自然，不出现多余手指、并指、短指或断裂；双腿与双足结构正常、脚趾数量正确、不出现多余肢体；画面只出现她一人，不出现其他人的头发、头部、手臂、手、肩膀或任何局部。无黑斑、无痣、无肤色不均、无面部硬阴影、无手部畸形、无多指少指、无多余手脚、无第二个人物。肤色为冷白皮，瓷白偏冷调，皮肤通透带一点空气感、整体均匀，不受环境光影响变成暖黄或蜡黄。
     ```

   - 赤足场景再加：`赤足脚趾数量正确、足背与脚踝结构自然`。
   - 花/道具类加：`画面里只出现这一支花，不出现花瓶、不出现第二支或第三支花`。
3. **cover**：2.35:1 横构图，左侧留文字区，含主文案（不带系列名）、副文案 `{编号} ｜ {标题}`、右上角署名 `老师 你的图掉了`（必须出现），整段用
   `【文字排版-必须完整保留，不得省略或简化任何一项】…【文字排版结束】` 包住，否则模型会漏字。

用 python 脚本生成 prompts.json，别手写 JSON。

### 4.4 出图

```bash
bash "$SKILL_DIR/generate-images.sh" \
  "$PROJECT/复刻写真系列/{编号}-{短标题}" "{小写编号如 r220}" doubao "Seedream 5.5"
```

- 平台固定 `doubao`，模型 `Seedream 5.5`，Node 20 已由脚本内置。
- **同篇复用同一标签页**（约束 6）。6 张正常 9-15 分钟。
- **串行**：上一批跑完再开下一批，不要并行（约束 16）。

只补单张时：

```bash
START_ITEM_INDEX=3 START_IMAGE_INDEX=4 END_ITEM_INDEX=3 \
  bash "$SKILL_DIR/generate-images.sh" "<dir>" "r220b" doubao "Seedream 5.5"
```

### 4.5 逐张验收（约束 8，必做）

六张全部打开看，逐项过：

| 检查项 | 不合格怎么办 |
|---|---|
| 手指数量、指形、并指断指 | 单张重出 |
| 多余手臂 / 多余腿 / 第三条腿 | 单张重出 |
| 赤足时脚趾数量与足背 | 单张重出 |
| 道具一致性（一枝花变一瓶花、花束换种类） | 单张重出，并在提示词加"不换花、不出现第二束" |
| 动作是否与正文写的那句一致 | 改提示词或改正文（两边必须一致） |
| 服装、场景、光线、色温是否五张统一 | 单张重出 |
| 脸上黑斑、痣、肤色不匀 | 单张重出 |
| 图片上有文字水印 | 单张重出 |
| 封面文案是否完整（主/副/署名三样都在） | 单张重出 |

### 4.6 写稿（wewrite）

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
  '{"flags":{"skip_publish":true,"skip_image_gen":true,"use_writer_model":false,"needs_onboard":false,"diagnosed_at":"2026-12-02"}}'
env -u PYTHONPATH WEWRITE_HOME="$WEWRITE_HOME" wewrite run step topic completed
```

然后手写 `$RUN_DIR/brief.yaml`、`claims.yaml`，再写 `draft.md`。

**draft.md 硬规则：**

- 一个 H1 + 五个小节，小节数 = body 图数。小节形式每期换（`## 标题` / `**加粗**` / `#01 编号` / 问答卡 / 纯自然段）。
- 内容配比：**生活情景 ≈30% + 提示词分享 ≈70%**。生活情景用两三句对话或一段短场景，不写大段景物。
- 第 1 节写 `{{PROMPT_FINAL}}` **裸占位符**——**不要自己包浅绿 div**，装配脚本会包；自己包会变成嵌套 div。
- 第 2-5 节写浅米色差量 div：

```html
<div style="background:#faf7f1; border-left: 3px solid #d9c9ae; padding: 12px 16px; border-radius: 4px; margin: 8px 0; font-size: 15px; line-height: 1.8; color: #333;">
改这一句，其余全部沿用母版：<br>
“{与 prompts.json 逐字一致的替换句}”
</div>
```

- 引号必须是中文弯引号 `“”`，内容必须与 `prompts.json` 里那条**逐字一致**。改了 prompts.json 就要回来改这里，否则校验报"差量句不匹配"。
- 图片占位按实际文件名写：`![](image-01.png)`。
- **禁止**专业拆解骨架：分层递进、版本对比、差异质问、变量实验、总结定论、参数对照表。
- **禁止**编造亲历、读者来信、具体时间地点；禁止"研究显示"式来源；禁止收藏/关注/点赞引导句。
- 避开 `spec.md`「文本指纹约束」的 AI 指纹词；段落长短 ≥2 倍差；句长要有伸缩。

写完先自检同质化：

```bash
cp "$RUN_DIR/draft.md" "$ART/.draft-check.md"
node "$SKILL_DIR/validate-article.mjs" "$ART/.draft-check.md" "$ART/prompts.json" --json \
  | python3 -c "import json,sys;[print(('OK' if r['ok'] else 'XX'),r['name'],r['detail'][:90]) for r in json.load(sys.stdin)['results'] if r['group']=='homogeneity']"
rm -f "$ART/.draft-check.md"
```

### 4.7 审稿与封存

把定稿写进 `$RUN_DIR/article.md`，写 `review-report.json`，然后：

```bash
wewrite run step write completed
wewrite run step review completed
wewrite run update --patch '{"editorial":{"decision":"pass","pass_number":1,"publishable":true}}'
wewrite run finish
```

（同样带两个前缀。）审稿 3 轮不过走 `pass_with_notes` 降级，别卡住流水线，但要在 run-state 记 `degraded: true`。

### 4.8 装配 + 校验

**往期回顾要排除自己、固定取 3 条**，否则校验第 15 项会假失败：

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

node "$SKILL_DIR/validate-article.mjs" "$ART/{编号}-{短标题}.md" "$ART/prompts.json"
```

**必须全绿才算完成。** 同质化项红 → 回 4.6 改初稿，不许手改装配产物凑检测。

### 4.9 封面说明、贴图、状态

- `封面.md`：封面提示词 + 封面文案（主/副/署名）+ `![](image-06.png)`。
- `image-text.md`：frontmatter（title/author/topics）+ 正文 80-160 字 + `回一句「{关键词}」，提示词发你。` + 6-8 标签 + 六行图片引用。
- `run-state.json`：7 维 + `recent_*` + `wewrite.run_id` + 平台/模型 + 标题与 `title_style` + `image_text_theme` + `images_done`。

### 4.10 收尾

1. 清单里 `- [ ]` → `- [x]`；失败的保留 `[ ]` 并在「产物记录」写原因。
2. `复刻写真系列/目录.md` 该行改 `是` 并挂文章链接。
3. 删临时文件：`job-*.json`、`image-job-*.json`、`job-result-*.json`、`.res-*.json`、`.draft-check.md`。

---

## 5. 发布（约束 14，每条必做）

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

- 文章默认 `--type news`，贴图必须 `--type newspic`。
- 返回 `success: true` 后把 `media_id` 写进 run-state（`article_media_id` / `image_text_media_id`），并置 `stage: 7`、`published: true`。
- **群发做不了也不要尝试**：一次只能群发一篇，交给用户在后台点。
- 返回 `40164 invalid ip` → 把出口 IP 告诉用户加白名单，加完重跑同一条命令，不要自己绕。
- 贴图必须跟文章一批发，不要只发文章。

## 6. 提交代码（约束 14）

```bash
cd "$PROJECT"
git add -A 复刻写真系列
git commit -m "feat: 完成 {编号} {标题}"
git push
```

- 每完成一批（1-3 条）就提交推送，不要攒到最后。
- `run-state.json` 与 `提示词反推/` 在 `.gitignore` 里，进度和 media_id 只存本地——交接以本地文件为准。
- 提交后 `git status -sb` 应显示与 `origin/main` 同步。

---

## 7. 已知故障与处理

| 现象 | 处理 |
|---|---|
| 返回「当前没有可用的图像生成工具 / 无法执行图片生成调用」 | 豆包侧偶发拒绝，与提示词无关。先用一句「一只白瓷杯放在木桌上」做极简测试确认链路；能出图就续跑，连续 4 次都拒等 10-15 分钟，**不要**改扩展代码 |
| 某张图只有 288×384 且带「豆包 AI 生成」水印 | 抓到了上一张的缩略图。用 `复刻写真系列/_tools/gen-fresh.sh <dir> <前缀> <起> <止>` 单张重出（一图一干净 tab，含尺寸校验） |
| 并行跑两批后插件找不到图 | 停掉第二批，改串行 |
| 海报类图上冒出真实城市名或整段英文 | 追加「画面上只出现中文，文字为虚构中文地名，不出现任何英文字母，不出现真实城市名、真实年份与真实邮编」，再单独重出 |
| 花/道具换了种类或数量翻倍 | 追加「画面里只出现这一支花，不出现花瓶、不出现第二支或第三支花」，单张重出 |
| 校验报「差量句不匹配」 | prompts.json 改过但正文没跟着改，两边同步 |
| 校验第 15 项假失败（跨篇重复） | 往期列表没排除自己，回 4.8 重取 |
| 出图脚本报 `TRIES` 相关的 shell 错误 | 用 python 改脚本，不要用 `sed -i ''`（macOS 下易错） |

---

## 8. 停下来问人的三个时刻

1. 同一篇连续 6 次重试仍出不来图（限流或扩展异常）；
2. 提示词本身与内容边界冲突（如要求未成年感、暴露），需要改写而不是照抄；
3. 微信返回 40164（IP 白名单）——只有用户能改。

其余情况自己判断，不要为小事打断。

---

## 9. 交付格式（每条完成后回一行）

```
✅ {编号} {标题}｜图 6/6｜校验全绿｜已发草稿箱｜{风格}×{人称}×{贴图角度}｜目录 `复刻写真系列/{编号}-{短标题}/`
```

重出过的写清哪几张、为什么：

```
♻️ {编号} 第 2、4 张重出：花束换成纯白玫瑰，与母版「浅粉奶白玫瑰配橙色花材」不一致
```

失败的写：

```
❌ {编号} 失败：{原因}｜已保留 [ ]，产物在 `…/`（已出图 N/6）
```
