if status is-interactive
    # Commands to run in interactive sessions can go here
end

function fish_greeting
    set -l os (uname -onrm)
    set -l fishv (fish --version)
    set -l now (date)
    set -l up (uptime --pretty)
    set -l since (uptime --since)
    set -l labels 'Debian GNU/Linux:' 'Fish Shell:' 'Date:' 'Uptime:' 'Since:'
    set -l values $os $fishv $now $up $since
    # widest info line (box column 32 + icon + label + value)
    set -l need 0
    for i in 1 2 3 4 5
        set need (math max $need, (string length --visible -- "$labels[$i] $values[$i]"))
    end
    set -g __zek_greeted 1
    if test $COLUMNS -ge (math 32 + 4 + $need)
        # wide: box beside the info (unchanged)
        echo \n
        echo '     ┏━━━━━━━━━━━━━━━━━━━━┓'\t\uf306 Debian GNU/Linux: (set_color cyan; echo $os; set_color normal)
        echo '     ┃ --= boy_deploy =-- ┃'\t\uf489 Fish Shell: (set_color cyan; echo $fishv; set_color normal)
        echo '     ┗━━━━━━━━━━━━━━━━━━━━┛'\t\ueab0 Date: (set_color cyan; echo $now; set_color normal)
        echo '                           '\t\ue38b Uptime: (set_color cyan; echo $up; set_color normal)
        echo '                           '\t\uf4e3 Since: (set_color cyan; echo $since; set_color normal)
        echo '                           '\t\uf004 Favs: (set_color cyan) \uf31a \ue61e \ue6a9 \ue62b \ue6ae \ue76e \ue702  (set_color normal)
        echo \n
    else
        # narrow: box on top, info below; lines cut with … only if still too long
        set -l icons \uf306 \uf489 \ueab0 \ue38b \uf4e3
        echo \n
        echo '     ┏━━━━━━━━━━━━━━━━━━━━┓'
        echo '     ┃ --= boy_deploy =-- ┃'
        echo '     ┗━━━━━━━━━━━━━━━━━━━━┛'
        for i in 1 2 3 4 5
            set -l pre "  $icons[$i] $labels[$i] "
            set -l room (math max 1, $COLUMNS - 1 - (string length --visible -- $pre))
            echo $pre(set_color cyan)(string shorten -m $room -- $values[$i])(set_color normal)
        end
        echo '  '\uf004 Favs: (set_color cyan) \uf31a \ue61e \ue6a9 \ue62b \ue6ae \ue76e \ue702  (set_color normal)
        echo \n
    end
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
