@echo off
cd /d %~dp0
echo Tiananmen Parade - open http://localhost:8000/ in your browser
echo First load needs internet for the Three.js / MuJoCo CDN.
python -m http.server 8000
pause
