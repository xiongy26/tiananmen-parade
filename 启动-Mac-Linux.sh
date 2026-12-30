#!/bin/bash
cd "$(dirname "$0")"
echo "天安门广场 · 机器人阅兵"
echo "浏览器打开 http://localhost:8000/ （首次加载需要联网从 CDN 拉 Three.js 与 MuJoCo）"
python3 -m http.server 8000
