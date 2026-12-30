# 天安门广场 · 机器人阅兵

一个单页浏览器演示：Three.js 搭的天安门广场国庆阅兵场景里，一排排宇树 G1 人形机器人端着礼仪步枪列队齐步走。

页面没有用任何预渲染动画或视频——机器人怎么迈腿、胳膊怎么摆、什么时候摔了又自己扶正，都是浏览器里 MuJoCo WASM 实时算出来的。

## 怎么看

用任意静态文件服务器打开本目录即可（需要联网，Three.js 和 MuJoCo 从 CDN 加载）：

```bash
git clone https://github.com/xiongy26/tiananmen-parade.git
cd tiananmen-parade
python3 -m http.server 8000
# 打开 http://localhost:8000/
```

首次打开要下载几 MB 的 Three.js 和 MuJoCo WASM，加载完可以离线看（浏览器缓存）。

## 操作

- **队形**：齐步走 / 立定
- **持枪**：肩枪携带 / 举枪展示（枪会跟着胳膊一起抬起来）
- **视角**：广场全景 / 跟随方阵 / 天安门前（拖动旋转、滚轮缩放、右键平移）
- **速度**：0.5× / 1× / 2×
- **方阵**：12 / 16 / 20 台切换（12 台为 3 列 × 4 排，16/20 台为 4 列 × 4~5 排）
- 左上角实时显示状态、方阵速度、自动扶正次数

方阵走过天安门前会自己绕回来继续走，不用管它。

## 场景里有什么

按国庆阅兵布置还原：天安门城台（五个有进深的门洞隧道、石框拱门、汉白玉栏杆、两侧马道）、城台正面的「中华人民共和国万岁 / 世界人民大团结万岁」竖幅、两层城楼与歇山金色屋顶（「天安门」匾额、红廊柱、棂花窗、彩画梁枋、屋脊正吻与檐口瓦、檐下大红灯笼一对）、城台前的金水河与五座汉白玉金水桥、前后两对华表（须弥座、云板、承露盘、蹲兽）、长安街路面与车道线、人民英雄纪念碑（浮雕须弥座与碑文）、中轴线国旗杆与飘动的红旗、两侧观礼台与「热烈祝贺机器人方阵表演」横幅、广场花坛与大花篮、长安街花柱与华灯（白球灯簇加红灯笼）、行道树、围观人群与气球串，广场东西两侧有大会堂/博物馆式的柱廊建筑作远景；机器人方阵后面跟着三辆彩车（鲜花车、红旗车、天安门微缩景观车）和一队摆臂迈步的群众方阵，天上有五架直升机梯队沿长安街飞过、一群白鸽绕圈。

## 机器人怎么走（技术要点）

- **物理**：MuJoCo WebAssembly（`@mujoco/mujoco` 4.1.0），物理步长 0.002 秒。方阵里每台机器人都是一份独立的 G1 模型（29 自由度），自己带浮动基座、关节、执行器，物理上互不干扰。
- **行走策略**：用开源策略 [aidana-burabayeva/g1-humanoid-locomotion](https://github.com/aidana-burabayeva/g1-humanoid-locomotion) 的 `model_33800`（在 MuJoCo Lab 中训练的感知型步态策略）。它输入 283 维观测（本体感知 + 187 点高度扫描），输出 29 维关节动作；策略权重由 ONNX 导出后以 base64 内嵌在 `index.html` 里，网页端用 JavaScript 手写前向计算跑推理（归一化 + 四层 ELU MLP：283→512→256→128→29），控制频率 50Hz。
- **队形怎么保持**：每台机器人的速度指令按它自己在方阵里的目标位置逐台修正（前后走位 + 横向对齐 + 航向回正），策略只管迈腿和平衡，站位由外层控制器兜住，所以队列能排整齐而不是各走各的。
- **端枪**：策略接管双腿和平衡，双臂关节被覆写成持枪姿势（肩枪 / 举枪两套预设，页面里可切换并平滑过渡）。步枪是挂在躯干上的道具模型（木纹枪托、弯弹匣、长枪管、折叠刺刀、背带），不参与物理碰撞。
- **摔倒会自动扶正**：某台机器人姿态或高度异常时，会被重置回队列位置，左上角计数。

## 已知限制

- 走的是训练好的感知型步态策略，在平地上很稳；偶尔有机器人摔倒，页面会自动扶正。
- 机器人身上是宇树官方 STL 网格模型（已减面），远看偏白、细节少。
- 步枪按 AK-47 建模（木托、木护木、弯弹匣在握把前方、导气管、准星护圈），握把对齐右手掌心、举枪时左手托护木；是道具模型，不参与物理碰撞。
- 首次打开需要联网加载 CDN 上的 Three.js 与 MuJoCo WASM。

## 文件结构

```text
.
├── index.html          # 整个页面：场景、物理、策略推理都在这一个文件里（含内嵌策略权重）
├── meshes/             # G1 官方网格模型（STL，减面后）
├── licenses/           # 第三方组件许可证原文
├── LICENSE             # 本项目代码的许可证（MIT）
└── THIRD_PARTY_NOTICES.md
```

除 `index.html` 引用的 `meshes/` 外没有其他本地依赖；Three.js 与 MuJoCo 通过 CDN 以 ES Module 方式加载。

## 致谢与许可证

- 页面代码与场景：MIT，见 [LICENSE](LICENSE)。
- G1 行走策略权重：[aidana-burabayeva/g1-humanoid-locomotion](https://github.com/aidana-burabayeva/g1-humanoid-locomotion)（Apache-2.0），见 [licenses/Apache-2.0-aidana.txt](licenses/Apache-2.0-aidana.txt)。
- G1 网格模型与机器人描述：Unitree Robotics（BSD-3-Clause，网格已减面修改），见 [licenses/Unitree-BSD-3-Clause.txt](licenses/Unitree-BSD-3-Clause.txt)。
- 机器人物理模型参数（关节结构、惯量、执行器刚度/阻尼）源自 MuJoCo Lab / unitree_rl_mjlab 的 G1 配置（Apache-2.0）。
- Three.js（MIT）与 MuJoCo WebAssembly（Apache-2.0）通过 CDN 加载，未打包进仓库。

详见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
