#!/usr/bin/env bash
# 每张图一个干净标签页串行出图（同标签页复用会抓到上一张的缩略图，故不复用）
# 用法: gen-fresh.sh <article_dir> <id_prefix> <start_idx> <end_idx>   # 索引 0-based，含首含尾
set -uo pipefail
export PATH=/Users/leo/.nvm/versions/node/v20.20.0/bin:$PATH
DIR="${1:?}"; PREFIX="${2:?}"; START="${3:?}"; END="${4:?}"
MODEL="${IMAGE_MODEL:-Seedream 5.5}"
cd "$DIR" || exit 1
for IDX in $(seq "$START" "$END"); do
  IMG=$(printf "image-%02d.png" $((IDX+1)))
  TRIES=4; T=0; OK=0
  while [ "$T" -lt "$TRIES" ] && [ "$OK" -eq 0 ]; do
    T=$((T+1))
    JOB="${PREFIX}_i${IDX}$([ "$T" -gt 1 ] && echo "r$T")"
    node -e "
      const fs=require('fs');
      const p=JSON.parse(fs.readFileSync('prompts.json','utf8'))[$IDX].prompt;
      const job={id:'$JOB',platform:'doubao',mode:'image',
        prompt:'JOB_ID: $JOB\n请立即生成图片。不要解释、不要分析、不要复述提示词，直接调用图像生成工具并输出图片。\n'+p,
        expectedImageCount:1, metadata:{doubaoModel:'$MODEL', closeTab:true}};
      fs.writeFileSync('job-$JOB.json', JSON.stringify(job,null,2));
    "
    auto-chat add "job-$JOB.json" --replace --platform doubao --model "$MODEL" >/dev/null 2>&1
    auto-chat dispatch --platform doubao "$JOB" >/dev/null 2>&1
    echo "▶ [$((IDX+1))] $JOB 提交（第 $T 次）"
    DEADLINE=$(( $(date +%s) + 420 ))
    while :; do
      auto-chat show "$JOB" --json > ".res-$JOB.json" 2>/dev/null || true
      ST=$(node -e "try{console.log(require('./.res-$JOB.json').status||'')}catch(e){console.log('')}" 2>/dev/null)
      [ "$ST" = "done" ] && break
      case "$ST" in failed*|error*|needs_manual*|stalled*|cancelled*) break;; esac
      [ "$(date +%s)" -gt "$DEADLINE" ] && break
      sleep 12
    done
    if [ "$ST" = "done" ]; then
      SRC=$(node -e "const r=require('./.res-$JOB.json');console.log((r.outputFiles||[])[0]||'')" 2>/dev/null)
      if [ -n "$SRC" ] && [ -f "$SRC" ]; then
        W=$(sips -g pixelWidth "$SRC" 2>/dev/null | awk '/pixelWidth/{print $2}')
        if [ "${W:-0}" -ge 800 ]; then cp "$SRC" "$IMG"; OK=1; echo "  ✅ $IMG (${W}px)"; else echo "  ⚠️ 尺寸过小 ${W}px，重来"; fi
      else echo "  ⚠️ 无输出文件"; fi
    else echo "  ❌ 状态 $ST"; fi
    [ "$OK" -eq 0 ] && sleep 6
  done
  if [ "$OK" -eq 0 ]; then echo "❌❌ 索引 $IDX 失败，停止"; exit 1; fi
  sleep 8
done
echo "🎉 完成 $START..$END"
