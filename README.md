# SATIMO SG24 偏心测量修正后端系统 (Eccentricity Correction)

纯后端项目，使用 MATLAB (Octave) 编写核心算法，结合 Python Flask 提供 RESTful API，处理 SATIMO SG24 近场暗室测试中天线偏心导致的远场方向图相位误差、增益及效率折损问题。

## 环境要求
- Docker
- Docker Compose

## 一键启动
在项目根目录运行以下命令进行一键启动：
```bash
docker compose up -d
```
服务默认运行在 `15000` 端口。

## API 测试与使用
您可以使用 `curl` 直接在终端发起测试请求。

**测试命令 (curl):**
```bash
curl -X POST http://localhost:15000/api/correct \
     -H "Content-Type: application/json" \
     -d '{
    "frequency": 2400000000,
    "dx": 0.05,
    "dy": 0.0,
    "dz": 0.02,
    "theta": [0.0, 1.5708, 3.1415],
    "phi": [0.0, 0.0, 0.0],
    "e_theta_real": [1.0, 0.8, 0.5],
    "e_theta_imag": [0.1, 0.2, 0.1],
    "e_phi_real": [0.5, 0.4, 0.2],
    "e_phi_imag": [0.0, 0.1, 0.0],
    "gain_origin": 2.1,
    "efficiency_origin": 0.65
}'
```

**参数说明:**
- `dx, dy, dz`: 被测物体的偏心偏移量 (单位: 米)。
- `theta, phi`: 球坐标系下的角度序列 (弧度)。
- `e_theta_*, e_phi_*`: 各个角度点对应的电场实部与虚部。
- `gain_origin, efficiency_origin`: 原始测试计算的增益(dBi)与效率。

**返回结果:**
返回修正后的增益 `corrected_gain`、修正后的效率 `corrected_efficiency`，以及经过相位补偿重构的远场辐射方向图的各个电场分量。
