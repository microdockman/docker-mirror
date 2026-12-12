#!/bin/bash
GHUSER=microdockman
sed -i 's/\r$//' images.txt

OK=0; FAIL=0
while read -r src <&3; do
  if [ -z "$src" ]; then continue; fi
  first="${src%%/*}"
  if [[ "$src" == */* && ( "$first" == *.* || "$first" == *:* ) ]]; then
    pull_src="$src"
  else
    name="${src#*/}"
    [ "$name" = "$src" ] && name="$src"
    tgt=$(echo "$name" | tr '[:upper:]' '[:lower:]' | sed 's|/|-|g')
    pull_src="ghcr.io/$GHUSER/$tgt"
  fi
  echo "===== 拉取 $pull_src  →  $src ====="
  if docker pull "$pull_src"; then
    if [ "$pull_src" != "$src" ]; then
      docker tag "$pull_src" "$src" || echo "TAG FAILED: $src"
    fi
    OK=$((OK+1))
  else
    echo "FAILED: $src"
    FAIL=$((FAIL+1))
  fi
done 3< images.txt
echo "========== 完成: 成功 $OK, 失败 $FAIL =========="
