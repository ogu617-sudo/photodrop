# PhotoDrop

纯静态的「前置摄像头拍照 → 自动上传 → 网页相册」小工具，托管在 GitHub Pages 上。

**现在已经部署好：**

| 地址 | 用途 |
| --- | --- |
| https://ogu617-sudo.github.io/photodrop/ | 相册首页，**打开就能看到所有照片，不用填任何东西** |
| https://ogu617-sudo.github.io/photodrop/#/capture | 拍摄页，`capture.sh` 打开的就是这个地址 |

拍摄页流程：打开 → 前置摄像头 → 倒数 3 秒 → 自动截一帧 → 上传进仓库 `photos/` → **自动跳转到 bing.com**。

```
photodrop/
├── index.html     网页（相册 + 拍摄页，单文件，无构建）
├── capture.sh     跨平台启动脚本
└── README.md
```

---

## 一、怎么用

### 1. 先在要拍照的手机上填一次令牌

看相册不需要令牌，**只有上传需要**，而且每台设备只需填一次：

1. GitHub → 头像 → Settings → 最下面 **Developer settings**
2. **Personal access tokens → Fine-grained tokens → Generate new token**
3. Repository access → **Only select repositories** → 勾 `photodrop`
4. Permissions → Repository permissions → **Contents: Read and write**
5. 生成后复制 `github_pat_` 开头那一串

然后在手机浏览器打开拍摄页，在弹出的面板里粘贴令牌 → 保存。令牌只存在这台设备的 localStorage，不会进代码、不会进仓库。

### 2. 跑脚本

```bash
# 安卓 Termux
pkg install termux-tools
sh capture.sh

# 苹果 a-Shell / iSH
sh capture.sh

# 桌面临时指定别的地址
PHOTODROP_URL=https://xxx.github.io/photodrop sh capture.sh
```

脚本只做三件事：拼出地址、唤起浏览器、把地址复制到剪贴板。

```bash
sh capture.sh            # 拍摄页（默认）
sh capture.sh gallery    # 相册页
sh capture.sh <网址>      # 任意网址
```

### 3. 建议加到主屏幕

Safari / Chrome 里「添加到主屏幕」，以后点图标 = 一键进拍摄页，不用每次开浏览器。

---

## 二、脚本能做什么、不能做什么

| 能做 | 不能做 |
| --- | --- |
| 唤起浏览器、直达拍摄页、复制网址 | 自己打开摄像头 |

**任何 shell 脚本都无法绕过系统沙箱直接调用摄像头。** Android 和 iOS 都只允许原生 App、或浏览器在获得用户授权后访问相机。所以取景和拍照由网页完成，`sh` 负责把用户送到那一页。

代价是浏览器每次都会弹一次「允许使用相机」——这是系统强制要求，无法静默绕过。iPhone 上如果页面刚打开时没反应，点一下屏幕上的「开始拍摄」按钮即可（iOS 要求摄像头必须由用户手势触发）。

---

## 三、想改的地方

| 想改什么 | 改哪里 |
| --- | --- |
| 上传后跳转到别的网址 | `index.html` 里的 `var AFTER_UPLOAD = 'https://www.bing.com/';` |
| 跳转前停留时长 | 同处的 `JUMP_DELAY`（毫秒） |
| 照片目录 | `DEFAULTS.dir`，默认 `photos` |
| 换仓库 / 换账号 | `DEFAULTS.owner`、`DEFAULTS.repo` |

改完直接提交到仓库，Pages 会自动重新构建。

---

## 四、照片是怎么存的

上传时网页调用 GitHub Contents API，做两件事：

1. 把 JPEG 提交成 `photos/IMG_年月日_时分秒_4位随机.jpg`
2. 更新 `photos/manifest.json`（照片清单）

相册列表分两条路径，为的是既快又不撞限额：

| 谁在看 | 怎么读 | 特点 |
| --- | --- | --- |
| 填过令牌的本机 | GitHub API 列目录 | 永远最新，5000 次/小时 |
| 任何访客 | 读 `photos/manifest.json`（raw CDN） | 不吃 API 限额、不用登录，最多晚 5 分钟 |

图片本身都走 `raw.githubusercontent.com`，不消耗 API 额度。

一张 1600px 的 JPEG 约 300–600 KB。GitHub 单仓库建议控制在 1 GB 以内。

> 清单的 5 分钟延迟来自 GitHub 的 CDN 缓存，页面已经做了兜底：把图片加载失败的卡片自动剔除，所以不会出现一堆裂图。

---

## 五、常见问题

**首页是空的**
`photos/` 目录在传第一张照片前是空的，页面会显示「还没有照片」，正常。

**刚传的照片在别的设备上看不到**
那台设备没填令牌，读的是 CDN 缓存的清单，最多晚 5 分钟。本机（填过令牌）永远是即时的。

**点开大图 / 删除没反应**
删除需要令牌。没填令牌的设备只能看。

**提示 401**：令牌失效或复制少了字符，重新生成一个。
**提示 403**：令牌没勾 `Contents: Read and write`，或没勾选这个仓库。
**提示 422**：同名文件已存在（几乎不会，文件名带随机后缀），或单文件超过 100 MB。

**照片是公开的吗**
这个仓库是 Public，任何人拿到 `github.io` 地址都能看，`raw` 图片链接也能直接访问。**这是公开相册，别传隐私内容。** 需要私密就得换私有仓库 + 付费 Pages，或改成需要登录的方案。

**上传完没跳到 bing**
可能被浏览器拦截。页面上有一行「正在跳转到 Bing…」的链接，点它也能走。

---

## 六、安全提醒

- 令牌权限只给 `Contents`、只给这一个仓库，并设过期时间
- 令牌存在本机 localStorage，**别在公共设备上填**
- 怀疑泄露：GitHub 后台 Revoke，重新生成，重新填一次
- 站点是纯静态的，没有后端、没有数据库，所有逻辑都在浏览器里跑