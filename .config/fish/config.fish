if status is-interactive
    # Commands to run in interactive sessions can go here
end

# fish_greeting: retro BIOS boot screen with an Energy Star-style logo (cyan), animated about 5 s.
# A redraw (terminal resize) shows the finished screen at once.
function __zek_g_at -a row col
    printf '\e8'
    test $row -gt 0; and printf '\e[%sB' $row
    printf '\e[%sG%s' $col (string join '' -- $argv[3..])
end
function __zek_g_nap
    test $__zek_g_fast = 1; or sleep $argv[1]
end
function fish_greeting
    set -g __zek_g_fast 0
    set -q __zek_greeted; and set __zek_g_fast 1
    set -g __zek_greeted 1

    set -l os (uname -onrm)
    set -l fishv (fish --version)
    set -l now (date)
    set -l up (uptime --pretty)
    set -l since (uptime --since)
    set -l favs (string join ' '       )
    set -l cpu (string replace -r '^[^:]*:\s*' '' -- (grep -m1 'model name' /proc/cpuinfo))
    set -l memk (string match -r '\d+' -- (grep MemTotal /proc/meminfo))
    set -l icons      
    set -l labels 'Debian GNU/Linux' 'Fish Shell' 'Date' 'Uptime' 'Since' 'Favs'
    set -l values $os $fishv $now $up $since $favs

    set -l C (set_color cyan)
    set -l B (set_color brcyan)
    set -l W (set_color brwhite)
    set -l D (set_color brblack)
    set -l N (set_color normal)

    set -l logo \
        '                                        ▟▖' \
        '                                       ▟█▙' \
        '                 ▄▄▄▄▄▄▄▄▄▄▄       ▝▜███████▛▘' \
        '            ▗▄▟██▀▀▀▀▀▀▀▀▀▀▀██▙▄▖     █████▌' \
        '          ▄██▀▘               ▝▀▜█▄▖ ▐█▀▘▀█▙' \
        '       ▗▟█▛▘                     ▝▀█▙▌     ▝' \
        '      ▄█▛▘                          ▀▀' \
        '    ▗▟█▘  ▄▄▖  ▗▄  ▗▄▖    ▄▄▖  ▗▄▖▄▄   ▄▄▄▄▖ ▗▄   ▄▖' \
        '   ▗█▛ ▗▟▛▜█▛▐███████▘ ▗▟▛▜█▛▐▛██▛▀▛▗▟▛▀▜█▛████  ██▘' \
        '  ▗█▛  ██▄█▀  ▐█▛ ▗█▌  ██▄█▀  ▗█▛   ██  ▟█▘ ▐█▌ ▐█▛' \
        '  ██  ▐██▘ ▗▄ ██  ▟█▗▄▟██▘ ▗▄ ██▘  ▐█▙▄██▛ ▗██ ▄██▘' \
        ' ▐█▘  ▝████▀ ▐█▘  ██▀▘▝████▀ ▐█▛   ▐█▛▘▟█▘ ▐██▀▜█▛' \
        ' ▜▛                              ▄█▀  ▗█▛      ▟█▘' \
        '                                ▟█▙▄▄▄█▛  ▗▄▄▄▟▛▘' \
        ' ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━' \
        '    E P A   P O L L U T I O N   P R E V E N T E R'
    set -l lw 54
    set -l h1 'boy_deploy Modular BIOS v4.51PG, An Energy Star Ally'
    set -l h2 'Copyright (C) 1984-2026, zek Software, Inc.'
    set -l p1 'boy_deploy Plug and Play BIOS Extension v1.0A'
    set -l p2 'Copyright (C) 2026, zek Software, Inc.'
    set -l id (date +%m/%d/%Y)'-ZEN-B450-BOYDEPLOY-00'
    set -l pre
    for i in 1 2 3 4 5 6
        set pre[$i] "  $icons[$i] "(string pad -r -c . -w 21 -- "$labels[$i] ")' '
    end

    # text width, then layout: logo right of text, logo above text, or no logo
    set -l tw (string length --visible -- $h1 $p1 "Memory Test :  $memk"K' OK' $cpu)
    for i in 1 2 3 4 5 6
        set -a tw (string length --visible -- "$pre[$i]$values[$i]")
    end
    set -l tw (math max (string join , $tw))
    # real size from the terminal: on a resize fish updates COLUMNS before LINES
    set -l cols $COLUMNS
    set -l rows $LINES
    set -l sz (string split ' ' -- (stty size 2>/dev/null))
    test (count $sz) -eq 2; and set rows $sz[1]; and set cols $sz[2]
    set -l lrow 0
    set -l lcol (math $cols - $lw)
    set -l t0 0
    set -l H 18
    if test $cols -lt (math $tw + 3 + $lw)
        if test $cols -ge (math $lw + 2); and test $rows -ge 38
            set lcol 2
            set t0 17
            set H 35
        else
            set logo
        end
        # values cut with … only if a line is still too long
        for i in 1 2 3 4 5 6
            set values[$i] (string shorten -m (math max 1, $cols - 1 - (string length --visible -- $pre[$i])) -- $values[$i])
        end
    end

    # Ctrl+C during the animation: bring back the cursor and the saved terminal modes (handler removes itself)
    function __zek_g_int --on-signal INT
        printf '\e[?25h'
        stty $__zek_g_tty 2>/dev/null
        functions -e __zek_g_int
    end
    set -g __zek_g_tty (stty -g 2>/dev/null)   # exact modes, put back at the end
    stty -echo 2>/dev/null
    printf '\e[?25l\n'                  # hide cursor
    printf '\n%.0s' (seq $H)            # reserve the space (scrolls if needed)
    printf '\e[%sA\r\e7' $H             # back to its top; save as anchor

    # power on: blinking cursor on a blank screen
    for k in 1 2
        __zek_g_at $t0 1 '_'
        __zek_g_nap 0.18
        __zek_g_at $t0 1 ' '
        __zek_g_nap 0.18
    end

    # logo paints in top to bottom
    for i in (seq (count $logo))
        __zek_g_at (math $lrow + $i - 1) $lcol $C$logo[$i]$N
        __zek_g_nap 0.03
    end

    __zek_g_at $t0 1 $W$h1$N
    __zek_g_at (math $t0 + 1) 1 $D$h2$N
    __zek_g_nap 0.4
    __zek_g_at (math $t0 + 3) 1 $cpu
    __zek_g_nap 0.3

    # memory test counts up; PC-speaker clicks in step, then the boot beep at OK (sound plays in the background)
    if test $__zek_g_fast = 0; and test -f ~/.config/fish/sounds/bios-post.wav; and command -q paplay
        paplay ~/.config/fish/sounds/bios-post.wav >/dev/null 2>&1 &
        disown
    end
    for k in (seq 1 20)
        __zek_g_at (math $t0 + 4) 1 'Memory Test :  '$C(math -s0 "$memk * $k / 20 / 1024 * 1024")'K'$N
        __zek_g_nap 0.03
    end
    __zek_g_at (math $t0 + 4) 1 'Memory Test :  '$C$memk'K'$N$B' OK'$N
    __zek_g_nap 0.35

    __zek_g_at (math $t0 + 6) 1 $W$p1$N
    __zek_g_at (math $t0 + 7) 1 $D$p2$N
    __zek_g_nap 0.3

    # detecting: label and dots, a pause, then the value
    for i in 1 2 3 4 5 6
        __zek_g_at (math $t0 + 8 + $i) 1 $pre[$i]
        __zek_g_nap 0.16
        __zek_g_at (math $t0 + 8 + $i) (math (string length --visible -- $pre[$i]) + 1) $C$values[$i]$N
        __zek_g_nap 0.08
    end
    __zek_g_nap 0.2

    __zek_g_at (math $t0 + 16) 1 'Press '$W'DEL'$N' to enter SETUP'
    __zek_g_at (math $t0 + 17) 1 $D$id$N
    __zek_g_nap 0.1

    printf '\e8\e[%sB\r\n' $H            # below the block
    printf '\e[?25h'                     # show cursor
    stty $__zek_g_tty 2>/dev/null
    functions -e __zek_g_int
end

# On resize, redraw the greeting at the new width, until the first command runs
function __zek_greeting_redraw --on-variable COLUMNS
    set -q __zek_greeted; or return
    clear
    fish_greeting
    # fish redraws its prompt from (prompt height - 1) lines up: leave that room
    printf '\n%.0s' (seq (math (count (fish_prompt)) - 1))
    commandline -f repaint
end
function __zek_greeting_redraw_off --on-event fish_preexec
    functions -e __zek_greeting_redraw __zek_greeting_redraw_off
end

# Separator after each command: exit status, duration, finish time (short, so it never wraps)
function __zek_sep_record --on-event fish_postexec
    set -l st $status
    set -l mark (set_color green)'✔ 0'
    test $st -ne 0; and set mark (set_color brred)"✘ $st"
    set -l dur (printf '%.1fs' (math $CMD_DURATION / 1000))
    test $CMD_DURATION -ge 60000; and set dur (math -s0 "floor($CMD_DURATION / 60000)")m(printf '%02d' (math -s0 "floor($CMD_DURATION / 1000) % 60"))s
    set -g __zek_sep (set_color brblack)'────' $mark(set_color white) '·' $dur '·' (date +%T) (set_color brblack)'────'(set_color normal)
    set -g __zek_sep_new 1
end
function __zek_sep_prompt --on-event fish_prompt
    # a new prompt without a command (empty Enter): no stale line
    set -q __zek_sep_new; and set -e __zek_sep_new; or set -e __zek_sep
end

function fish_prompt
    printf '\n%s' (set_color 002225)
    printf "%s" "$__zek_sep"  # status line from __zek_sep_record (was full-width dashes)
    printf '\n%s' (set_color normal)
    printf '\n╺╾┬╼╸%s%s %s@%s %s%s%s%s%s%s%s%s%s%s\n  │\n  ╰╼╸\ue285 ' \
      (set_color -b black)(set_color cyan)\ue0b2(set_color normal) \
      (set_color -b cyan)(set_color black)\uf306 $USER $hostname (set_color normal) \
      (set_color -b brblack)(set_color black)' '\uf07c' '(prompt_pwd)' '(set_color normal) \
      (set_color -b black)(set_color brblack)\ue0b0(set_color normal) \
      (set_color -b white)(set_color black)\ue0b0(set_color normal) \
      (set_color -b white)(set_color black)' '\ue725(fish_git_prompt)(set_color normal) \
      (set_color -b black)(set_color white)\ue0b0(set_color normal)
end

# intro
unimatrix -s 100 -a -f -w

#
# alias for dotfiles tracker
#
alias config='/usr/bin/git --git-dir=$HOME/.cfg --work-tree=$HOME'

#
# aliases for exa
#
alias ls='exa --icons'
alias ll='exa -lah --icons'

#
# alias for elevated nvim
#
alias sunvim='sudo -E -s /opt/nvim/nvim'

#
# Paths for:
#
# - Neovim 
# - Zig
# - Node JS
# - nginx
# - IntelliJ
# - Maven 3.5.0
# - cursor ai
# - spring-boot-cli (For creating spring projects)
# - .local bin in the home (e.g. claude)
#
fish_add_path "/opt/nvim"
#fish_add_path "/opt/zig/zig-linux-x86_64-0.13.0"
fish_add_path "/opt/zig/zig-x86_64-linux-0.15.2"
#fish_add_path "/opt/nodejs/node-v20.15.1-linux-x64/bin"
fish_add_path "/opt/nodejs/node-v24.22.0-linux-x64/bin"
fish_add_path "/opt/nginx/sbin"
fish_add_path "/opt/intellij/idea-IC-241.18034.62/bin"
fish_add_path "/opt/maven/3.5.0/apache-maven-3.5.0/bin"
fish_add_path "/opt/cursorai/"
fish_add_path "/opt/spring-boot-cli/spring-4.0.3/bin"
fish_add_path "/home/zek/.local/bin"

#
# JAVA_HOME
#
# - Oracle JDK 8
# - Open JDK 24
# - Open JDK 25 (Eclipse Temurin)
# 
set -gx JAVA_HOME /opt/java/jdk-25.0.3+9/
#set -gx JAVA_HOME /opt/java/jdk-24.0.1
# set -gx JAVA_HOME /opt/java/oracle-jdk8/jdk1.8.0_202
set -gx PATH $JAVA_HOME/bin $PATH 


# END OF FILE
