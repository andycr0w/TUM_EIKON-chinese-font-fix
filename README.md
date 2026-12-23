# TUM-EIKON Rechnerräume KDE Chinese Font Fix

Install Chinese fonts without sudo in TUM EIKON Rechnerräume.

为你的TUM机房电脑安装中文语言包——专门为慕尼黑工业大学主校区的EI专业的学生们准备的汉化包。

以下操作内容需要在命令行工具中打开，主校区机房电脑的命令行工具位置如下：

1.Meta键(也就是Win键)打开菜单栏 → Konsole(KDE的命令行工具)

或者

2.Ctrl + Alt + T 直接打开 Konsole。

然后就可以顺着接下来的流程一个一个把内容复制粘贴进去了。
(终端中复制粘贴要 +Shift ：Ctrl + Shift + C/ Ctrl + Shift + V )

## Install

```bash
git clone https://github.com/andycr0w/TUM_EIKON-chinese-font-fix.git
cd TUM_EIKON-chinese-font-fix.git

chmod +x install.sh
./install.sh
```

## Uninstall

```bash
chmod +x uninstall.sh
./uninstall.sh
```

## Install ShuRuFa

安装输入法（德语键盘，请注意Z和Y的位置是颠倒的）
```bash
bash install_pinyin.sh
```

立即试打

```bash
bash install_pinyin.sh run kate
```

1.新建一个文本，点击`New Session`


2.输入`nihao`看看能不能打出`你好`


安装完成后，通常需要重新登录（Restart），之后在任务栏中输入法图标处切换。

（快捷键为`Ctrl + Space`或`Shift`）
