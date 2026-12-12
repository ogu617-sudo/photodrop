# PhotoDrop

一个纯静态的「前置摄像头拍照 → 自动上传 → 网页相册」小工具。

- 网页托管在 **GitHub Pages**，打开即看所有照片
- 照片就是仓库里的真实文件（`photos/` 目录），不依赖任何第三方图床
- `capture.sh` 在 **安卓和苹果** 上都能跑，唤起浏览器进入拍摄页

```
photodrop/
├── index.html     网页（相册 + 拍摄页，单文件，无需构建）
├── capture.sh     跨平台启动脚本
└── README.md
```

---

## 一、部署到 GitHub（5 分钟）

### 1. 建仓库并上传

在 GitHub 新建一个 **Public** 仓库，名字随意，例如 `photodrop`。然后把 `index.html`、`capture.sh`、`README.md` 三个文件传上去（网页上「Add file → Upload files」拖进去即可）。

命令行方式：

```bash
cd photodrop
git init -b main
git add .
git commit -m "init photodrop"
git remote add origin https://github.com/你的用户名/photodrop.git
git push -u origin main
```

### 2. 打开 Pages

仓库 → **Settings → Pages**：

- Source 选 `Deploy from a branch`
- Branch 选 `main`，目录选 `/ (root)`，Save

等 1 分钟左右，地址就是：

```
https://你的用户名.github.io/photodrop/
```

**必须是 https**，否则浏览器不允许调用摄像头。GitHub Pages 默认就是 https，没问题。

### 3. 生成访问令牌

照片要写回仓库，需要一把只有这个仓库权限的令牌：

1. GitHub → Settings → Developer settings → **Personal access tokens → Fine-grained tokens**
2. Generate new token
3. Repository access → **Only select repositories** → 勾选 `photodrop`
4. Permissions → Repository permissions → **Contents: Read and write**
5. 生成后复制 `github_pat_` 开头的一整串

### 4. 首次打开网页

用手机或电脑打开 `https://你的用户名.github.io/photodrop/`，会弹出设置面板，填：

| 字段 | 填什么 |
| --- | --- |
| GitHub 用户名 | 例如 `zhangsan` |
| 仓库名 | 例如 `photodrop` |
| 访问令牌 | 第 3 步复制的 `github_pat_...` |

点「保存并连接」。配置只存在**这台设备这个浏览器**的 localStorage 里，不会写进代码、不会提交到仓库。

填好后就能拍照了：点右上角「拍摄」→ 允许相机 → 倒数 3 秒自动拍 → 自动上传 → 回相册就能看到。

---

## 二、手机上跑 sh 脚本

### 安卓（Termux）

```bash
# 应用商店或 F-Droid 装 Termux，然后：
pkg install termux-tools
# 把 capture.sh 放到手机里，或直接新建：
#   先改脚本里的 BASE_URL
sh capture.sh
```

`termux-open-url` 会唤起默认浏览器打开拍摄页。

### 苹果（a-Shell / iSH）

iOS 不能直接双击运行 `.sh`，需要一个能跑 shell 的 App：

1. App Store 装 **a-Shell**（免费）
2. 把 `capture.sh` 拷进 a-Shell 的目录（或用 `pickFolder` 授权文件夹）
3. 改掉脚本里的 `BASE_URL`
4. 运行：

```bash
sh capture.sh
```

脚本会调用 `open` 把网址交给 Safari。

> 更省事的苹果方案：直接用**快捷指令**建一个「打开 URL」的动作，指向 `https://你的用户名.github.io/photodrop/#/capture`，效果完全一样。

### macOS / Linux 桌面

```bash
chmod +x capture.sh
./capture.sh            # 拍摄页
./capture.sh gallery    # 相册页
```

### 脚本能做什么、不能做什么

| 能做 | 不能做 |
| --- | --- |
| 唤起浏览器、直达拍摄页、把网址复制到剪贴板 | 自己打开摄像头 |

**任何 shell 脚本都无法绕过系统沙箱直接调用摄像头。** Android 和 iOS 都只允许原生 App 或浏览器（在有用户授权的前提下）访问相机。所以真正的取景和拍照由网页完成，`sh` 负责把用户送到那一页。也正因为如此，浏览器每次都会弹一次「允许使用相机」——这不是缺陷，是系统的强制要求，无法静默绕过。

**建议**：在 Safari / Chrome 里把这个页面「添加到主屏幕」，之后点图标就等于一键进入拍摄页。

---

## 三、照片是怎么存的

上传时网页会调用 GitHub 的 Contents API，把 JPEG 提交成 `photos/IMG_年月日_时分秒_4位随机.jpg`。

- 相册页读取 `photos/` 目录列表，按文件名倒序（最新的在最前）
- 点开可以看大图、下载、删除（删除会同时删仓库里的文件）
- 仓库是 Public 的话，图片走 `raw.githubusercontent.com`，速度快、不消耗 API 额度

数据量参考：一张 1600px 的 JPEG 约 300–600 KB，几百张照片也就一两百 MB，GitHub 单仓库建议控制在 1 GB 以内。

---

## 四、常见问题

**打开相册是空的 / 提示 404**
`photos/` 目录在传第一张照片前不存在，返回 404 属于正常。同样要确认仓库名、用户名没写错。

**提示 401**
令牌失效或复制少了字符，重新生成一个。

**提示 403**
令牌没有勾 `Contents: Read and write`，或者勾了但没勾选这个仓库。

**私有仓库能用吗**
可以上传，但 GitHub Pages 对私有仓库需要付费账户；而且私有仓库的图片链接需要鉴权，页面走的是带令牌的 API 兜底加载，速度会慢一些。**想省事就用 Public 仓库，相册本身不带密码。**

**照片是公开的吗**
如果仓库是 Public，任何人拿到 `github.io` 地址都能看，`raw` 图片链接也能直接访问。这是个公开相册，别传隐私照片。需要私密就换私有仓库 + 付费 Pages，或者改成只允许本人查看的方案。

**相机打不开**
必须 https；iOS 上还要点一下页面上的按钮（系统要求摄像头必须由用户手势触发）；如果之前拒绝过权限，去浏览器的站点设置里重新允许。

**上传失败：422**
同名文件已存在（几乎不会，文件名带随机后缀），或图片超过 GitHub 单个文件 100 MB 的限制。

---

## 五、安全提醒

- 令牌权限只给 `Contents`，只给这一个仓库，设一个过期时间
- 令牌存在本地 localStorage，**不要在公共电脑上填**
- 怀疑泄露：GitHub 后台 Revoke 掉，重新生成，网页里重新填一次
- 不要把这个站点当私人相册用，它天生是公开的