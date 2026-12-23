#!/usr/bin/env bash
# TUM EIKON • Fcitx 5 for one KDE user. Run with bash, without sudo.
set -euo pipefail

root="${HOME:?}/.local/share/eikon-pinyin"
config=${XDG_CONFIG_HOME:-$HOME/.config}
env_file="$config/plasma-workspace/env/eikon-pinyin.sh"
desktop="$config/autostart/eikon-pinyin.desktop"
arch=x86_64-linux-gnu
lib="$root/usr/lib/$arch"
marker='TUM EIKON Pinyin v1'

fail() { echo "错误：$*" >&2; exit 1; }

# Debian 12 main/binary-amd64/Packages.xz (signed InRelease, SHA256
# 9e0b5aabb2465b3d2e7a7fe27f9913846277833f7a2826e7767acccff5b588c5).
packages() {
    cat <<'PACKAGES'
5dee71e870b4b5f9abf2d01967c93e602b7c1eb9868fe330fb52697236e712aa pool/main/f/fcitx5/fcitx5_5.0.21-3_amd64.deb
0706f58201fc7ee698f7cadc60e254d91dd54f353f1288cf837587d68eb9dcee pool/main/f/fcitx5/fcitx5-data_5.0.21-3_all.deb
31b143af9b092c578455ae708d6971009d20ecb6ce610e901ac5a08edad13789 pool/main/f/fcitx5/fcitx5-modules_5.0.21-3_amd64.deb
f52f5e125483a118ac2e62f56b48c9cf2f74776960910119630149ddb2c588ce pool/main/f/fcitx5/libfcitx5config6_5.0.21-3_amd64.deb
201f74667609a3d5980fc42d2dcff997b9013d53e5487311b7553c9429f4983e pool/main/f/fcitx5/libfcitx5core7_5.0.21-3_amd64.deb
45357bc9d1c2af79a256dbab83bbf2939e742c45047c03ccce7f5c1bb0d4542d pool/main/f/fcitx5/libfcitx5utils2_5.0.21-3_amd64.deb
54be51da6f7f0816d89a0f01046f6bc41db5400bd743d93de155afb601d9bfcd pool/main/f/fcitx5-chinese-addons/fcitx5-pinyin_5.0.16-1_amd64.deb
a700c69650490e74e9740f5078364a801a1244c1607d3e59ef1568fce56defbc pool/main/f/fcitx5-chinese-addons/fcitx5-chinese-addons-data_5.0.16-1_all.deb
432cbf6592833593be48d2655d88967a2f70c9253563971437d72502b85096a3 pool/main/f/fcitx5-chinese-addons/fcitx5-module-punctuation_5.0.16-1_amd64.deb
231d7e7a14f0ea88942f926f13f1bb3f49404201dee2229cb16d664f96902d86 pool/main/b/boost1.74/libboost-iostreams1.74.0_1.74.0+ds1-21_amd64.deb
0739ce30597e1a7376a16e60c333def5e6420fb485d6dc070a6eddfb8cf2d152 pool/main/libi/libime/libimecore0_1.0.16-1_amd64.deb
31a0436452d134ba11d258b44654b5d6423e3058ebb05067eaa1fc02dd40cfb3 pool/main/libi/libime/libimepinyin0_1.0.16-1_amd64.deb
bf63d7dedfbb80e161dbdd8d47c39a57e5c51a7fbe02934eeb21807a93b5933d pool/main/libi/libime/libime-data_1.0.16-1_all.deb
a9363f915fbefc8ae1ddab3a8147b6c77fdeaa8adb8ab580bc130601d1539665 pool/main/libi/libime/libime-data-language-model_1.0.16-1_amd64.deb
5b4986bcd83e4de03d487087aa0ba650d9330567081e5a14860db895013d6d38 pool/main/x/xcb-util-wm/libxcb-ewmh2_0.4.1-1.1_amd64.deb
1c757f57c6927732f7a2d20f5586cc14f9bef3e921f077c552a95e4487b84537 pool/main/x/xcb-imdkit/libxcb-imdkit1_1.0.4-3_amd64.deb
488be52113bc5d6db9b7f078102f3984ff4f1eb85108ef099b6811b25e3a0dcf pool/main/f/fcitx5-gtk/fcitx5-frontend-gtk3_5.0.21-1_amd64.deb
05364d5f4a6dee0413079194f3bad086fe6e3a4deb331a279293e025a31a7f94 pool/main/f/fcitx5-gtk/libfcitx5gclient2_5.0.21-1_amd64.deb
0364b90e81faabbb9569076063952c7bcbf07f83d954a2f2602a163d65be60e6 pool/main/p/patchelf/patchelf_0.14.3-1+b1_amd64.deb
adf6f8a4418db5bc27df7b10cfdd5a602b6e4f9d82ebf9718aeaa35cfe36acec pool/main/f/fcitx5-qt/fcitx5-frontend-qt5_5.0.16-1+b3_amd64.deb
4c187e9396f9481172b6e55be8d1aeb61d42b545c51318a7304b200af4797b88 pool/main/f/fcitx5-qt/libfcitx5-qt1_5.0.16-1+b3_amd64.deb
PACKAGES
    # Qt uses private ABI symbols. Debian 13's Qt 6.8 needs a newer plugin.
    # trixie/main/binary-amd64/Packages.xz (signed InRelease, SHA256
    # be3d7d96a040eda0505c1808cccc67f183bbc05dff0842c50f88e6c396557412).
    local qt
    qt=$(dpkg-query -W -f='${Version}' libqt6core6t64 2>/dev/null || :)
    if [[ -n $qt ]] && dpkg --compare-versions "$qt" ge 6.8; then
        cat <<'PACKAGES'
ee6b3f8a15ab3e6ec0c8e70e356e4262e286f315a39eae0b2c55aacdb7f01984 pool/main/f/fcitx5-qt/fcitx5-frontend-qt6_5.1.9-1+b1_amd64.deb
691be5f8b59fa946b009e917df9785a7e51497190acd1e11cfe9f7e3c6e9f3ce pool/main/f/fcitx5-qt/libfcitx5-qt6-1_5.1.9-1+b1_amd64.deb
PACKAGES
    else
        cat <<'PACKAGES'
010877631e99e63bd2d81fb8bd19fc11d413aa3fe488724f58e2e6bcdb8150ba pool/main/f/fcitx5-qt/fcitx5-frontend-qt6_5.0.16-1+b3_amd64.deb
175a1843b01719707a81b6a2a8b07fb2324762286f68204723755c4435dcf1b5 pool/main/f/fcitx5-qt/libfcitx5-qt6-1_5.0.16-1+b3_amd64.deb
PACKAGES
    fi
}

fetch_packages() {
    local hash path file
    while read -r hash path; do
        file=${path##*/}
        echo "  $file"
        if [[ -n ${EIKON_DEB_DIR:-} ]]; then
            cp -- "$EIKON_DEB_DIR/$file" "$stage/pkg.deb"
        elif command -v curl >/dev/null; then
            curl -fsSL --retry 2 --connect-timeout 15 --max-time 180 \
                "https://deb.debian.org/debian/$path" -o "$stage/pkg.deb"
        else
            wget -q --timeout=30 --tries=3 "https://deb.debian.org/debian/$path" -O "$stage/pkg.deb"
        fi
        printf '%s  %s\n' "$hash" "$stage/pkg.deb" | sha256sum --check --status ||
            fail "$file 校验失败，已停止安装。"
        dpkg-deb -x "$stage/pkg.deb" "$stage"
    done <<< "$(packages)"
    rm -- "$stage/pkg.deb"
}

prepare_clients() {
    local libs="$stage/usr/lib/$arch" plugin cache
    local gtk=gtk-3.0/3.0.0/immodules/im-fcitx5.so
    # Only these plugins need private libraries. Don't change LD_LIBRARY_PATH for KDE.
    for plugin in "$libs"/qt{5,6}/plugins/platforminputcontexts/libfcitx5platforminputcontextplugin.so "$libs/$gtk"; do
        # shellcheck disable=SC2016  # ORIGIN is expanded by the dynamic loader.
        "$stage/usr/bin/patchelf" --set-rpath '$ORIGIN/../../..' "$plugin"
        if LC_ALL=C ldd -r "$plugin" 2>&1 | grep -E 'not found|undefined symbol' >/dev/null; then
            echo "提示：系统缺少兼容的运行库，对应程序可能无法使用 ${plugin#"$libs"/}" >&2
        fi
    done
    cache="/usr/lib/$arch/gtk-3.0/3.0.0/immodules.cache"
    {
        printf '"%s"\n' "$lib/$gtk"
        printf '"fcitx" "Fcitx5" "fcitx5" "/usr/locale" "ja:ko:zh:*"\n\n'
        if [[ -r $cache ]]; then cat "$cache"; fi
    } > "$stage/gtk.cache"

    # Plasma sources this as a POSIX shell script at login.
    cat > "$stage/env.sh" <<'ENV'
# Managed by TUM EIKON Pinyin
_eikon="$HOME/.local/share/eikon-pinyin"
if [ -x "$_eikon/usr/bin/fcitx5" ]; then
    _lib="$_eikon/usr/lib/x86_64-linux-gnu"
    export QT_PLUGIN_PATH="$_lib/qt5/plugins:$_lib/qt6/plugins${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}"
    export GTK_IM_MODULE_FILE="$_eikon/gtk.cache"
    export GTK_IM_MODULE=fcitx QT_IM_MODULE=fcitx XMODIFIERS=@im=fcitx
    unset _lib
fi
unset _eikon
ENV
    chmod 700 "$stage/env.sh"
    cat > "$stage/autostart.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=EIKON Pinyin
Name[zh_CN]=EIKON 拼音
Exec=/bin/bash "$root/install-pinyin.sh" start
OnlyShowIn=KDE;
Terminal=false
EOF
}

prepare_profile() {
    local layout=${EIKON_LAYOUT:-}
    if [[ -z $layout && -n ${DISPLAY:-} && ${XDG_SESSION_TYPE:-} != wayland ]]; then
        layout=$(LC_ALL=C setxkbmap -query 2>/dev/null | awk '/^layout:/ {split($2,a,","); print a[1]}' || :)
    fi
    layout=${layout:-de}
    [[ $layout =~ ^[a-z][a-z0-9_-]*$ ]] || fail "无效的键盘布局：$layout"
    echo "键盘布局：$layout"
    mkdir -p "$stage/config/conf" "$stage/data"
    printf 'Allow Overriding System XKB Settings=False\n' > "$stage/config/conf/xcb.conf"
    cat > "$stage/config/profile" <<EOF
[Groups/0]
Name=Default
Default Layout=$layout
DefaultIM=pinyin

[Groups/0/Items/0]
Name=keyboard-$layout
Layout=

[Groups/0/Items/1]
Name=pinyin
Layout=

[GroupOrder]
0=Default
EOF
}

installed() {
    [[ ! -L $root && -f $root/.installed && $(<"$root/.installed") == "$marker" ]]
}

register_login() {
    local file template
    mkdir -p "${env_file%/*}" "${desktop%/*}"
    for file in "$env_file" "$desktop"; do
        template="$root/env.sh"
        if [[ $file == "$desktop" ]]; then template="$root/autostart.desktop"; fi
        if [[ ! -e $file && ! -L $file ]]; then cp -n -- "$template" "$file"; fi
        cmp -s "$template" "$file" || fail "未覆盖已有文件：$file"
    done
}

install_pinyin() {
    local tool file
    [[ $(uname -sm) == 'Linux x86_64' ]] || fail '仅支持 x86_64 Linux。'
    [[ $HOME == /* && $HOME =~ ^[[:alnum:]/._\ -]+$ ]] || fail '不支持此 HOME 路径。'
    for tool in dpkg-deb sha256sum ldd gdbus; do
        command -v "$tool" >/dev/null || fail "缺少 $tool"
    done
    umask 077
    if installed; then
        register_login
        echo '已安装。请注销后重新登录 KDE，按 Ctrl+空格 切换拼音。'
        return
    fi
    for file in "$root" "$env_file" "$desktop"; do
        [[ ! -e $file && ! -L $file ]] || fail "为保护已有文件，未覆盖 $file"
    done
    if [[ -z ${EIKON_DEB_DIR:-} ]] && ! command -v curl >/dev/null && ! command -v wget >/dev/null; then
        fail '下载需要 curl 或 wget。'
    fi
    mkdir -p "${root%/*}"
    stage=$(mktemp -d "${root%/*}/.eikon-pinyin.XXXXXXXX")
    trap 'rm -rf -- "$stage"' EXIT
    prepare_profile
    fetch_packages
    prepare_clients
    # Check runtime dependencies before registering anything with Plasma.
    local libs="$stage/usr/lib/$arch" missing
    LD_LIBRARY_PATH="$libs" "$stage/usr/bin/fcitx5" -v
    missing=$(LC_ALL=C LD_LIBRARY_PATH="$libs" ldd "$libs"/fcitx5/lib{pinyin,punctuation,classicui,xcb,xim,dbus,dbusfrontend}.so |
        awk '/not found/ {print $1}' | sort -u)
    [[ -z $missing ]] || fail "系统缺少动态库：$missing"
    cp -- "${BASH_SOURCE[0]}" "$stage/install-pinyin.sh"
    echo "$marker" > "$stage/.installed"
    mv -T -- "$stage" "$root"
    trap - EXIT
    register_login
    echo '安装完成。请注销并重新登录 KDE。按 Ctrl+空格，输入 nihao，按空格选「你好」。'
    echo '现在试用：bash install-pinyin.sh run kate'
}

# Only control our own process on this login's D-Bus session.
owner_pid() {
    local result
    result=$(gdbus call --session --dest org.freedesktop.DBus --object-path /org/freedesktop/DBus \
        --method org.freedesktop.DBus.GetConnectionUnixProcessID org.fcitx.Fcitx5 2>/dev/null) || return 1
    [[ $result =~ uint32\ ([0-9]+) ]] || return 1
    echo "${BASH_REMATCH[1]}"
}

start_pinyin() {
    installed || fail '请先安装拼音。'
    local pid
    if pid=$(owner_pid); then
        [[ /proc/$pid/exe -ef $root/usr/bin/fcitx5 ]] || fail '已有其他 Fcitx 5 实例在运行，未替换。'
        return
    fi
    [[ -n ${DISPLAY:-}${WAYLAND_DISPLAY:-} ]] || fail '请在 KDE 图形会话中启动。'
    (
        export LD_LIBRARY_PATH="$lib" FCITX_ADDON_DIRS="$lib/fcitx5" LIBIME_MODEL_DIRS="$lib/libime"
        export FCITX_CONFIG_HOME="$root/config" FCITX_DATA_HOME="$root/data"
        export FCITX_DATA_DIRS="$root/usr/share/fcitx5"
        export XDG_DATA_DIRS="$root/usr/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
        export XMODIFIERS=@im=fcitx
        exec "$root/usr/bin/fcitx5" -d --disable=ibusfrontend,fcitx4frontend,cloudpinyin,clipboard,spell
    ) > "$root/start.log" 2>&1
    for ((i=0; i<60; i++)); do
        if pid=$(owner_pid) && [[ /proc/$pid/exe -ef $root/usr/bin/fcitx5 ]]; then return; fi
        sleep 0.1
    done
    fail "启动失败，请查看 $root/start.log"
}

uninstall_pinyin() {
    local pid
    installed || fail "没有找到本脚本安装的拼音：$root"
    if pid=$(owner_pid) && [[ /proc/$pid/exe -ef $root/usr/bin/fcitx5 ]]; then
        LD_LIBRARY_PATH="$lib" "$root/usr/bin/fcitx5-remote" -e
        for ((i=0; i<50; i++)); do
            [[ /proc/$pid/exe -ef $root/usr/bin/fcitx5 ]] || break
            sleep 0.1
        done
        [[ ! /proc/$pid/exe -ef $root/usr/bin/fcitx5 ]] || fail '请先退出 EIKON 拼音。'
    fi
    if cmp -s "$root/env.sh" "$env_file"; then rm -- "$env_file"; fi
    if cmp -s "$root/autostart.desktop" "$desktop"; then rm -- "$desktop"; fi
    rm -rf -- "$root"
    echo '已卸载 EIKON 拼音和它的本地学习记录。请注销后重新登录。'
}

case ${1:-install} in
    install) install_pinyin ;;
    start) start_pinyin ;;
    run)
        shift
        (( $# )) || fail '用法：bash install-pinyin.sh run kate'
        start_pinyin
        # shellcheck source=/dev/null
        source "$root/env.sh"
        exec "$@"
        ;;
    uninstall) uninstall_pinyin ;;
    *) fail '用法：bash install-pinyin.sh [install | start | run 程序 | uninstall]' ;;
esac
