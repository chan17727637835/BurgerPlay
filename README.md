![BurgerPlay · Only iOS](docs/images/burgerplay-banner.webp)

[English](README.en.md) · **简体中文** · [来源官网](https://www.carwithin.top/) · [下载与安装](#下载与安装)

[![Platform: Only iOS 16.0+](https://img.shields.io/badge/Only%20iOS-16.0%2B-0A84FF)](#下载与安装) [![Status: released](https://img.shields.io/badge/status-released-brightgreen)](#快速开始) [![Version: v1.2.0](https://img.shields.io/badge/BurgerPlay-v1.2.0-3366cc)](https://github.com/chan17727637835/BurgerPlay) [![Based on CarWithin](https://img.shields.io/badge/based%20on-CarWithin%201.5.0-5856D6)](https://github.com/xmz28/CarWithin) [![AGPL-3.0](https://img.shields.io/badge/license-AGPL--3.0-7357ac)](LICENSE)

## 🍔 简介

**BurgerPlay** 来源于开源项目 [CarWithin](https://github.com/xmz28/CarWithin)，是一款面向 **iOS（Only iOS）** 深度定制的本机 CarPlay 与摩托车仪表投屏工具。

它可以直接在 iPhone 上运行 Apple CarPlay，并将导航、音乐与界面流畅投射至兼容的摩托车全彩仪表、无线 CarLife/CarLink 车机、AirPlay 设备或局域网浏览器；同时针对常见踏板与仿赛车型进行了**零黑边满屏比例调校**、**专属 Wi-Fi 自动识别切换**。

---

## ✨ 核心特性

- **自由车库（最多 5 台）**
  - 支持在「设置 → 我的车库」自由增删最多 **5 台常用车辆**，每台车独立绑定专属仪表 Wi-Fi 预设。
  - 1～2 台车采用双车并排一键切换，3～5 台车自动切换为可横向滑动车位栏，并支持展台左右滑动 / 箭头切换。
  - 支持 **Wi-Fi 自动切换车辆**，连上对应仪表热点后自动匹配车型与投屏参数。
- **实车实测 · 满屏无黑边调校**
  - **升仕 150X**：专属 `1600×736 → 800×368 @30 FPS` 满屏异形仪表方案。
  - **极核 AE8 S+ MY24**：专属 `1600×800 → 800×400 @30 FPS` 满屏直连方案。
  - 支持 **2× 超清 / 1× 低温省电** 两档画质切换，兼顾清晰度与长途骑行控温。
- **精简 20 项预设 & 12 款实拍车型图**
  - 仅保留高频实用的 **极核、升仕、张雪** 三大摩托车品牌及 **4 种通用输出**，品牌次页面去冗余前缀并配齐透明底实拍缩略图。
- **同步 CarWithin 1.5.0 底层与骑行体验升级**
  - 支持 **随车自动化**（出画后自动锁屏、断电 5/10/30/60 秒后自动停止投屏）、**启动后自动全屏**、**CarPlay 超大图标（实验）**、**GPS 数字仪表兼容/混合分屏模式**、浏览器 `http://c.local/` 短地址，以及通话与蓝牙音频中断后的后台恢复优化。
  - 支持 **横屏车把支架模式**（横屏自动切换左右分栏布局）、**锁屏与后台保活**、**画中画**、**副屏纯地图**（高德 / 百度 / 苹果地图）、**灵动岛 / 实时活动**及 **BMS 电池卡片**。

---

## 🏍️ 支持的车型与输出方式

| 分类 | 支持型号 / 模式 | 说明 |
| :--- | :--- | :--- |
| **升仕（ZONTES）** | 150X、175V（26 款）、368E、368G、703RR | 5 款全配实拍图；150X 专属满屏无黑边 |
| **极核（ZEEHO）** | AE8 S+ MY24、AE4 MAX 二代、AE6 PRO、SE+、AE4 SE、AE5i、EZ4、AE4 一代 | 4 款主力车型配实拍图；AE8 S+ MY24 满屏优化 |
| **张雪（ZXMOTO）** | 820RR、500RR（25）、500RR（26） | 3 款全配实拍图；支持 EYLink / 实验协议 |
| **通用输出** | 浏览器（HTTP/HTTPS）、CarLife、CarLink（实验）、AirPlay | 适配主流汽车车机、平板与大屏设备 |

---

## 🚀 快速开始

1. **连接仪表 Wi-Fi**：在 iPhone 系统设置中连接对应摩托车仪表热点（如升仕 `ZT****88`、极核 `DIRECT-go-ZEEHO-****6D` 等）。
2. **选择车辆**：打开 **BurgerPlay**，在首页切换目标车辆（或在「设置 → 我的车库」添加并绑定你的车型与 Wi-Fi）。
3. **启动投屏**：点击 **「启动本机 CarPlay」**，按仪表提示进入投屏导航页即可出画。
4. **权限建议**：若需锁屏继续运行，请在 iPhone `设置 → 通用 → CarPlay → BurgerPlay` 中开启 **「锁定时允许 CarPlay」**；开启定位权限（仅读取当前 Wi-Fi 名称）可启用自动切车功能。

---

## 📦 下载与安装

- 本项目仅支持 **iOS 16.0 及以上** 系统（不支持 Android）。
- 仓库内的源码可通过 Xcode 或 [Codemagic](https://codemagic.io/) 云端 macOS 编译为未签名 `.ipa`。
- 安装到 iPhone 需使用 **TrollStore（巨魔） / Sideloadly / AltStore / SideStore / 爱思助手** 等工具自行签名安装。
- 出于合规与安全要求，本开源仓库**不包含**任何私有证书或 MFi 身份资源。

---

## 💬 关注与交流

- **抖音号**：`13155A3_1312F04`（App 内「设置 → 支持 → 关注作者」可一键复制）
- **项目地址**：[https://github.com/chan17727637835/BurgerPlay](https://github.com/chan17727637835/BurgerPlay)

---

## 📄 开源协议与致谢

本项目基于 [CarWithin](https://github.com/xmz28/CarWithin)（Copyright © 2026 xmz28）进行二次开发与界面/车型定制，继续遵循 **[GNU Affero General Public License v3.0 (AGPL-3.0)](LICENSE)** 开源协议发布。第三方组件版权说明详见 [THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt)。
