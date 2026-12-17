> Archived upstream/local source documentation, retained for attribution.
> Some paths, datasets and methods mentioned below are not included in this release.
> Use the repository root README.md for current installation and execution instructions.

# AAAI 2023 张量压缩感知实验

本目录整理自 `ctv_cs_tensor`，对应论文 *Tensor Compressive Sensing Fused Low-Rankness and Local-Smoothness* 的高光谱和视频实验，以及补充材料中使用同一组对比方法的多光谱和有噪声实验。

## 目录

| 位置 | 内容 |
|---|---|
| `demo_tctv_cs_hsi.m` | 高光谱与多光谱实验入口 |
| `demo_tctv_cs_video.m` | 视频实验入口 |
| `TCTV/` | 论文方法的 ADMM 和 PCG 求解器，DCT 和 DFT 共用 |
| `competing_methods/HSI/` | SparCS、TVAL3、JTTV。JTTV 对应原脚本的 `funHSI.m` |
| `competing_methods/video/` | TV-DCT、MC-BCS-SPL、3DTV |
| `competing_methods/shared/TNN/` | 高光谱、多光谱和视频共用的 TNN |
| `competing_methods/shared/RTCS/` | RTCS 的三阶张量 MATLAB 实现 |
| `competing_methods/shared/TrimTIHT/` | TrimTIHT 的 Tucker 秩 MATLAB 实现 |
| `lib/` | Walsh–Hadamard 采样、差分、张量变换及评价指标 |
| `data/` | 正文及补充实验所需的高光谱、多光谱和视频数据 |
| `results/` | 运行后按实验类型和数据集保存结果 |
| `private/` | 两个入口共用的实验流程，负责采样、调度和保存 |

## 运行

在 Windows x64 的 MATLAB 中，将当前文件夹切换到本目录。原采样算子与 MC-BCS-SPL 使用随代码附带的 `.mexw64`，并需要 Statistics and Machine Learning Toolbox（`randsample`）和 Image Processing Toolbox（`dctmtx`、`wiener2` 等）。

```matlab
% 正文实验的单个采样率。0.01 表示 1%。
hsi = demo_tctv_cs_hsi("DCMall", 0.01);
video = demo_tctv_cs_video("Container", 0.10);

% 补充实验。固定 5% 的采样率，在观测值上加入高斯噪声。
noise = demo_tctv_cs_hsi("Urbanpart", 0.05, [0.01 0.02 0.03 0.04]);
```

| 入口 | 数据集参数 | 默认采样率 |
|---|---|---|
| 高光谱及多光谱 | `"DCMall"`、`"Urbanpart"`、`"Toy"`、`"Cloth"` | 0.3%、1%、5%、10% |
| 视频 | `"Container"`、`"News"`、`"Fountain"`、`"ShoppingMall"` | 1%、5%、10%、15%、20%、25%、30% |

可在高光谱入口的第 4 个参数或视频入口的第 3 个参数传入较小的迭代上限，用于快速检查迭代求解器。MC-BCS-SPL 采用原实现自己的迭代设置。每组采样率和噪声设置写入单独的 MAT 文件，其中包含参考张量、重建结果和逐波段或逐帧指标。每次调用也会写入一份汇总 CSV，记录平均指标和求解耗时。

## 新增对比方法

两个现有入口均运行 RTCS 和 TrimTIHT。它们直接使用 TCTV 当前实验中的同一个 Walsh–Hadamard 算子 `A` 和同一观测向量 `y`。求解器只需要 `A`、`y` 和张量尺寸，TrimTIHT 还需要目标 Tucker 秩。

- **RTCS** 使用 MATLAB 独立实现论文算法 1 的三阶张量情形，采用第三维 FFT、各方向循环差分及 PCG。默认 `Lambda=0.01`、`Mu=0.001`，方向权重、Welsch 和秩尺度系数均为 `0.5`。论文对比应记录实际使用的参数。 [AAAI 2026 论文](https://ojs.aaai.org/index.php/AAAI/article/view/39862)
- **TrimTIHT** 使用论文算法 1，剔除绝对值最大的残差分量后计算梯度，再做 Tucker 硬阈值。现有入口使用 `min(dim,[16 16 6])`，步长为 `1`，HOOI 更新两轮。采样器每帧或波段保留一个直流测量，因此入口把剔除数限制在切片数的四分之一以内，降低迭代初期丢失整体亮度的风险。原论文使用高斯及结构化高斯观测，这里的步长、秩和剔除比例是当前算子的起始配置，正式实验可在验证集上选定。 [论文](https://arxiv.org/html/2502.02843) · [作者 Python 代码](https://github.com/shambhavi-suri/Low-Rank-Tensor-Recovery)

已有测量时，可从项目根目录单独调用求解器。使用脚本内的 Walsh–Hadamard 对象时，也需加入 `lib/sampling`。

```matlab
addpath('competing_methods/shared/RTCS', 'competing_methods/shared/TrimTIHT', ...
    'lib/differences', 'lib/tensor');
[xRTCS, rtcsInfo] = rtcs_cs(A, y, dim, Lambda=0.01, MaxIter=200);
trimFraction = min(0.05,0.25*dim(3)/numel(y));
[xTrim, trimInfo] = trimtiht_cs(A, y, dim, min(dim,[16 16 6]), ...
    TrimFraction=trimFraction, MaxIter=200);
```

## 与原材料的对应关系

- 高光谱使用随代码提供的 `pure_DCmall.mat` 和 `pure_Urbanpart.mat`，尺寸与正文一致。视频 `News.mat` 来自原数据包的 `video10.mat`，根据论文第 40 帧画面对照识别；`container.mat` 来自同级公开版代码附件。
- 视频比较前 64 帧。MC-BCS-SPL 使用第 65 帧作为最后一组的参考帧，关键帧采样率为 70%，内部使用分块观测。其余视频方法共用 Walsh–Hadamard 观测。
- 参数以原高光谱和视频入口中可核对的设置为基础。原目录没有提供论文中每个数据集和采样率对应的完整参数表，默认参数用于运行比较，不代表逐项复刻原表数值。
- 保留原 `msqia` 实验口径的 PSNR、SSIM 和 ERGAS。逐波段 ERGAS 沿用同一公式，视频只汇总 PSNR、SSIM 和耗时。结果路径相对于本目录。
