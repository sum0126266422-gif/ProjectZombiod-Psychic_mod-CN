# 超能力者 · End 修改器 · 快捷栏

Project Zomboid（僵尸毁灭工程）Build 42 的三个模组。游戏版本 42.23.0。

当前版本：超能力者 3.5，快捷栏 1.5，修改器 1.5。一起联机的人版本要一样。

- **和朋友联机**：每个人装「超能力者」和「快捷栏」两个。服主自己再多装一个「修改器」
- **自己一个人玩**：三个都可以装

English version: [ProjectZombiod-Psychic_mod-EN](https://github.com/sum0126266422-gif/ProjectZombiod-Psychic_mod-EN)

![技能画面](docs/effects.jpg)

## 一句话安装

把下面这句话发给能在你电脑上执行命令的 AI（Claude Code、Codex、Cursor 这类）：

```
帮我安装这个 Project Zomboid 模组：https://github.com/sum0126266422-gif/ProjectZombiod-Psychic_mod-CN ，照仓库里的 AI-INSTALL.md 做。
```

这样装的是「超能力者」和「快捷栏」。自己是服主，或者单机想用修改器，就在后面加一句「修改器也要装」。

网页版的聊天 AI 不能碰你的电脑，只能教你下面的步骤。

### 不用 AI，自己装

先关掉游戏。打开 PowerShell（按 Win 键，输入 powershell，回车），贴上这一行，回车：

```powershell
irm https://raw.githubusercontent.com/sum0126266422-gif/ProjectZombiod-Psychic_mod-CN/main/install.ps1 | iex
```

修改器也要的话，换成这一行：

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/sum0126266422-gif/ProjectZombiod-Psychic_mod-CN/main/install.ps1))) -All
```

Linux、Steam Deck、macOS：

```sh
curl -fsSL https://raw.githubusercontent.com/sum0126266422-gif/ProjectZombiod-Psychic_mod-CN/main/install.sh | sh
```

修改器也要的话，最后的 `sh` 换成 `sh -s -- --all`。

安装脚本会核对每个文件，把旧版移到 `Zomboid/mods-backup`，再放进新版。以后更新也是同一句话、同一行命令。

想完全手动：点页面上的「Code」再点「Download ZIP」，解压后把 `mods` 里的 `EndEsper` 和 `EndTrainerBar` 放进 `%USERPROFILE%\Zomboid\mods`（以前装过的 `EndEsper`、`EndTrainerBar`、`EndTrainer` 先删掉）。`EndTrainer` 是修改器，要用才放。

## 里面有什么

| 模组 | 做什么 |
| --- | --- |
| 超能力者 | 363 种超能力、754 个主动技能，等级 F、E、D、C、B、A、S、非凡、传说、神、系统。还有觉醒卷轴、清洗卷轴、强化药剂、武器品质和词条 |
| 快捷栏 | 屏幕下面十格，数字键 1 到 0，四页可以换 |
| 修改器（另外装） | 按 End 打开：物品、人物、队友、车辆、建筑、天气、技能、传送，都能改 |

全部能力和技能的说明：打开 [docs/codex.html](docs/codex.html)，点右上角的下载按钮，再用浏览器打开。

技能会打碎墙、家具、树和车，碎掉的东西按真实物理倒下、掉落：

![破坏和物理](docs/physics.jpg)

## 怎么用

- 按住 `Z` `T` `G` `Y` 蓄力，松开就朝鼠标放技能。很快按一下，还是这个键原来的功能
- 按 `;`（L 右边）打开超能力窗口：说明、设置、改按键都在里面
- 单机新建角色时，职业列表里「無業」下面可以选 F 到 C 级的超能力者，野外也有极低的几率找到 F 级觉醒卷轴和强化药剂
- 装了修改器的话，按 `End` 打开，里面什么等级的能力都能直接选。单机不用密钥

## 语言

- 游戏是中文，模组就显示中文；游戏是别的语言，模组显示英文
- 想换：按 `;`，在「设置」里点「语言」；或者在修改器的「设置 > 界面设置」里选。重新开游戏后生效
- [英文版仓库](https://github.com/sum0126266422-gif/ProjectZombiod-Psychic_mod-EN) 的脚本和这里一样，装中文版和装英文版的人可以一起联机

## 联机

- 每个玩家都要装「超能力者」和「快捷栏」，而且文件必须完全一样。用上面的方法装的就是一样的。自己改过文件，会被服务器踢出去
- 加入别人的服务器，不用自己在「模組」里打勾
- 联机时不能在新角色页面选超能力，野外也找不到卷轴。服主用修改器把觉醒卷轴给谁，谁读了才会觉醒
- 开服的人：服务器的模组列表里只放「超能力者」和「快捷栏」。「修改器」装在自己电脑上就行，不要放进列表，不然朋友也得装它才进得来。进了服务器按 `End`，输入密钥。密钥只有模组作者有
- 修改器的「超能力 > 觉醒·清洗卷轴」页面可以选一个在线的朋友，直接把卷轴放进他的背包
- 专用服务器：两个模组的文件夹也要放进服务器的 `Zomboid/mods`，设置文件里写 `Mods=\EndTrainerBar;\EndEsper`
- 有人让时间停止，其他玩家也动不了。技能打到其他玩家，和打到丧尸一样会受伤
- 不想互相伤害：服主按 `;`，在「设置」里关掉「技能对其他玩家有效」

## 卸载

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/sum0126266422-gif/ProjectZombiod-Psychic_mod-CN/main/install.ps1))) -Uninstall
```

---

**English:** mods for Project Zomboid Build 42 (42.23.0): superpowers, a quickbar and, for single player and server owners, an End-key trainer. This is the Chinese package, the English one is [here](https://github.com/sum0126266422-gif/ProjectZombiod-Psychic_mod-EN). AI agents: follow [AI-INSTALL.md](AI-INSTALL.md).
