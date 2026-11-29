## Fish may use global cache $HOME/.config/fish/fish_variables, so adjustments
## may require deletion of that file.

if status is-interactive
  # Commands to run in interactive sessions can go here
  # export variables
  # set -x MyVariable SomeValue, --export
  # erase variable
  # set -e MyVariable
  # append/prepend to list $PATH (echo $PATH, count $PATH)
  # set PATH $PATH /usr/local/bin
  # indexing has beginning 1 or backwards from -1, slices $PATH[-1..2]
  # for val in $PATH
  #   echo "entry: $val"
  # end
  # echo In (pwd), running $(uname)
  # set os (uname)
  # Command substitutions without a dollar are not expanded within quotes
  # => ${HOME} is invalid, use {$HOME} is valid. or use $HOME
  # touch "testing_$(date +%s).txt"
  # set myfile "$(cat myfile)"
  # printf '|%s|' $myfile
  # exist status: echo $status
  # set --query returns the number of variables it queried that weren’t set
  # for x in (seq 5)
  #   touch file_$x.txt
  # end
  # remote matching string from path from PATH
  # set PATH (string match -v /usr/local/bin $PATH)
  # universal variables

  # dont use -U, since it flushes variables to disk and leads to fish_variables being written
  # use -g for global in memory and possibly -x for export

  # syntax check: fish -n ~/.config/fish/config.fish
  # Starting with fish 4.9+ no fish_variables like __fish_initialized are being
  # used, unless -U is being used via set -U __fish_initialized 4300 to check
  # for last version that needed migration
  set -g fish_greeting # no welcome spam
  # no annoying ../../ typing
  alias ...="cd ../.."
  alias ....="cd ../../.."
  alias .....="cd ../../../.."
  alias ......="cd ../../../../.."
  alias .......="cd ../../../../../.."
  alias ........="cd ../../../../../../.."
  alias .........="cd ../../../../../../../.."
  alias ..........="cd ../../../../../../../../.."
  alias ...........="cd ../../../../../../../../../.."
  alias ............="cd ../../../../../../../../../../.."
  alias .............="cd ../../../../../../../../../../../.."

  # fix $? and $$
  function bind_status
    commandline -i (echo '$status')
  end
  function bind_self
    commandline -i (echo '$fish_pid')
  end
  function fish_user_key_bindings
    bind '$?' bind_status
    bind '$$' bind_self
  end
  # fix !!
  function bangbang --on-event fish_postexec
    abbr -g !! $argv[1]
  end

  # idea
  # make completions for word, wordlist and complete line
  # https://fishshell.com/docs/current/cmds/complete.html
  # https://stackoverflow.com/questions/45439939/getting-part-of-autocomplete
  # bind \cf accept-autosuggestion backward-kill-bigword

  #### ported sources ####
  # source "$HOME/dotfiles/.config/shells/aliases"
  # source "$HOME/dotfiles/.config/shells/aliases_git"

  # git abbreviations and aliases
  source "$HOME/.config/fish/git.fish"

  # PATH settings
  fish_add_path -g "$HOME/.cargo/bin"
  fish_add_path -g "$HOME/.local/bin"
  fish_add_path -g "$HOME/.local/appimages"
  fish_add_path -g "$HOME/.local/cerberus/bin"
  fish_add_path -g "$HOME/dev/zdev/zig/master/rel/bin" # zig stages 3
  fish_add_path -g "$HOME/.luarocks/bin"
  fish_add_path -g "$HOME/.local/nvim/bin" # neovim testing
  # scr/bLLVM.sh
  # Default LLVM installation uses incorrect shared libs on Chimera Linux,
  # so for simplicity use system LLVM tooling.
  # fish_add_path -g "$HOME/dev/git/cpp/llvm-project/build-release/bin" # llvm tooling

  # download as instructed by https://tug.org/texlive/quickinstall.html
  if test -e "$HOME/texlive_path"
    cat "$HOME/texlive_path" | read -l texlive_path
    # echo $texlive_path
    fish_add_path -g "$texlive_path"
  end

  if test "$XDG_SESSION_TYPE" = "wayland"
    set -gx QT_QPA_PLATFORM "wayland"
    set -gx GDK_BACKEND "wayland"
    set -gx CLUTTER_BACKEND "wayland"
  end

  set -gx EDITOR "nvim"

  #set -gx GPG_TTY "$(tty)"
  #set -gx SSH_AUTH_SOCK $(gpgconf --list-dirs agent-ssh-socket)
  # gpgconf --launch "gpg-agent"
  # trap "gpgconf --kill gpg-agent" exit
  # gpgconf --kill gpg-agent
  # gpg-connect-agent reloadagent /bye
  # gpg-connect-agent updatestartuptty /bye >/dev/null
  # GIT_VERB=1 git push

  # if test -z (pgrep ssh-agent | string collect)
  # end
  # eval (ssh-agent -c)
  # set -gx SSH_AUTH_SOCK $SSH_AUTH_SOCK
  # set -gx SSH_AGENT_PID $SSH_AGENT_PID
  # trap "ssh-agent -k" exit

  # type -q implies: command -q, builtin -q, functions -q

  if command -q docker; and not command -q podman
    alias podman 'docker'
  end
  if command -q zoxide ##==quickjumper
    zoxide init fish | source
  end
  if command -q direnv ##==autoenv
    direnv hook fish | source
  end
  # if command -q opam ##==opam configuration (ocaml packages)
  #   eval (opam env)
  #   source /home/misterspoon/.opam/opam-init/init.fish > /dev/null 2> /dev/null; or true
  # end

  alias l ' ls --color=auto --hyperlink=auto --group-directories-first -h'
  abbr --add -g sus ' systemctl suspend'

  # machine sort: when scripting for machine output, use LC_ALL=C.UTF-8
  # human sort: when scripting for human output, use LC_ALL=en_US.UTF-8 or the desktop defaults
  alias msort 'LC_COLLATE=C.UTF-8 sort'
  alias hsort 'LC_COLLATE=en_US.UTF-8 sort'
  complete -c msort -w sort
  complete -c hsort -w sort

  # abbr --add -g           via ' {$HOME}/.local/appimages/nvim.appimage'
  # # abbr --add -g          jvia ' firejail {$HOME}/.local/appimages/nvim.appimage'
  # abbr --add -g          cvia ' {$HOME}/.local/appimages/nvim.appimage -u NONE'
  # abbr --add -g          dvia ' {$HOME}/.local/appimages/nvim.appimage -u DEFAULT'
  # abbr --add -g       histupa ' {$HOME}/.local/appimages/nvim.appimage "/var/log/"' # pacman.log or apt/
  # abbr --add -g      aliasesa ' {$HOME}/.local/appimages/nvim.appimage "$HOME/dotfiles/.config/shells/aliases"'
  # abbr --add -g       bashrca ' {$HOME}/.local/appimages/nvim.appimage "$HOME/dotfiles/.bashrc"'
  # abbr --add -g       fishrca ' {$HOME}/.local/appimages/nvim.appimage "$HOME/.config/fish/config.fish"'
  # abbr --add -g          dfsa ' {$HOME}/.local/appimages/nvim.appimage "$HOME/dotfiles/"'
  # abbr --add -g  aliases_gita ' {$HOME}/.local/appimages/nvim.appimage "$HOME/dotfiles/.config/shells/aliases_git"'
  # abbr --add -g  aliases_nixa ' {$HOME}/.local/appimages/nvim.appimage "$HOME/dotfiles/.config/shells/aliases_nix"'
  # abbr --add -g    templatesa ' {$HOME}/.local/appimages/nvim.appimage "$HOME/dotfiles/templates"'

  #abbr --add -g            vi ' {$HOME}/.local/nvim/bin/nvim'
  # abbr --add -g             v ' nvim'
  # abbr --add -g            vi ' nvim'
  # abbr --add -g           jvi ' firejail nvim'
  # abbr --add -g           cvi ' nvim -u NONE'
  # abbr --add -g           dvi ' nvim -u DEFAULT'
  abbr --add -g        histup ' nvim "/var/log/"' # pacman.log or apt/
  abbr --add -g       aliases ' nvim "$HOME/dotfiles/.config/shells/aliases"'
  abbr --add -g        fishrc ' nvim "$HOME/dotfiles/.config/fish/config.fish"'
  # abbr --add -g           dfs ' {$HOME}/.local/appimages/nvim.appimage "$HOME/dotfiles/"'
  abbr --add -g   aliases_git ' nvim "$HOME/dotfiles/.config/shells/aliases_git"'
  abbr --add -g   aliases_nix ' nvim "$HOME/dotfiles/.config/shells/aliases_nix"'
  abbr --add -g     templates ' nvim "$HOME/dotfiles/templates"'

  # curl -Ss0 zigtar && tar -xf zigtar
  # ./scr/fetchZig.sh 0.17.1
  # ~/my/zig-0.17.1/zig build install --prefix ~/.local/nvim-master
  # test -e ~/.local/nvim-master/bin/nvim && echo "custom nvim exists"
  # ln -s ~/.config/nvim ~/.config/nvim-master
  # ls -ld ~/.config/nvim-master
  # cleanup: rm ~/.config/nvim-master
  alias nv 'NVIM_APPNAME=nvim-master CC="zig cc" CXX="zig c++" ~/.local/nvim-master/bin/nvim'
  function ndev-update -d "Serialize basic Nix development shell"
      nix print-dev-env > .dev-env.sh
  end
  function ndev -d "Fast load basic Nix development shell"
      if not test -f .dev-env.sh; or test flake.nix -nt .dev-env.sh; or test flake.lock -nt .dev-env.sh
          ndev-update; or return 1
      end

      if test (count $argv) -eq 0
          bash -c 'source .dev-env.sh && exec fish'
      else
          bash -c 'source .dev-env.sh && exec "$@"' _ $argv
      end
  end
  complete -c ndev -w 'command'

  # neovim installation needs manual fixups to remove additional installed parsers, because c and c++ parsers are very broken:
  # rm ~/.local/nvim/lib/nvim/parser/c.so
  # rm ~/.local/nvim/lib/nvim/parser/cpp.so
  # abbr --add -g          nb ' {$HOME}/dev/git/cpp/mold/build/mold -run make CMAKE_BUILD_TYPE=RelWithDebInfo CMAKE_INSTALL_PREFIX=$HOME/.local/nvim install'
  # abbr --add -g        nbnj ' firejail --noprofile {$HOME}/dev/git/cpp/mold/build/mold -run make CMAKE_BUILD_TYPE=RelWithDebInfo CMAKE_INSTALL_PREFIX=$HOME/.local/nvim install'
  # abbr --add -g      nbnjnm ' firejail --noprofile make CMAKE_BUILD_TYPE=RelWithDebInfo CMAKE_INSTALL_PREFIX=$HOME/.local/nvim install'
  # abbr --add -g        nbnm ' make CMAKE_BUILD_TYPE=RelWithDebInfo CMAKE_INSTALL_PREFIX=$HOME/.local/nvim install'
  # abbr --add -g         nbz ' CC="zcc.sh" make CMAKE_BUILD_TYPE=RelWithDebInfo CMAKE_INSTALL_PREFIX=$HOME/.local/nvim DEPS_CMAKE_FLAGS="-DCMAKE_CC_COMPILER=zig\ cc" install'
  # abbr --add -g      nbasan ' CMAKE_EXTRA_FLAGS="-DCMAKE_C_COMPILER=clang -DCLANG_ASAN_UBSAN=1" make CMAKE_BUILD_TYPE=RelWithDebInfo CMAKE_INSTALL_PREFIX=$HOME/.local/asan_nvim install'

  # abbr --add -g  zbcmdeb ' mkdir -p build/ && cd build/ && cmake .. -DCMAKE_BUILD_TYPE=Debug -DCMAKE_PREFIX_PATH="$HOME/dev/git/bootstrap/zig-bootstrap/musl/out/host/" -GNinja && time ninja install  && cd ..'
  # abbr --add -g  zbdeb ' {$HOME}/dev/git/zi/zig/master/buildrel/stage3/bin/zig build -p deb -Doptimize=Debug --search-prefix "$HOME/dev/git/bootstrap/zig-bootstrap/musl/out/x86_64-linux-musl-native" --zig-lib-dir lib -Dstatic-llvm'
  # abbr --add -g  zdeb ' {$HOME}/dev/git/zi/zig/master/rel/bin/zig build -p deb -Doptimize=Debug --search-prefix "$HOME/dev/git/bootstrap/zig-bootstrap/musl/out/x86_64-linux-musl-native" --zig-lib-dir lib -Dstatic-llvm'
  # abbr --add -g  zbcmrel ' mkdir -p buildrel/ && cd buildrel/ && cmake .. -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="$HOME/dev/git/bootstrap/zig-bootstrap/musl/out/host/" -GNinja && time ninja install && cd ..'
  # abbr --add -g  zbrel ' {$HOME}/dev/git/zi/zig/master/buildrel/stage3/bin/zig build -p rel -Doptimize=ReleaseSafe --search-prefix "$HOME/dev/git/bootstrap/zig-bootstrap/musl/out/x86_64-linux-musl-native" --zig-lib-dir lib -Dstatic-llvm'
  # abbr --add -g  zrel ' {$HOME}/dev/git/zi/zig/master/rel/bin/zig build -p rel -Doptimize=ReleaseSafe --search-prefix "$HOME/dev/git/bootstrap/zig-bootstrap/musl/out/x86_64-linux-musl-native" --zig-lib-dir lib -Dstatic-llvm'

  # Commands assume:
  # * directory structure: zdev/zig/master zdev/zig-bootstrap/master
  # * zdev/zig-bootstrap/master: CMAKE_GENERATOR=Ninja ./build x86_64-linux-musl native
  #   + enabling checks: -DLLVM_ENABLE_ASSERTIONS=ON \
  #   + preventing oom: -DLLVM_PARALLEL_LINK_JOBS=1 \

  # use instead --zig-lib=./lib
  abbr --add -g  zbdeb ' set -lx ZIG_LIB_DIR lib; ./buildrel/stage3/bin/zig build -p deb -Doptimize=Debug --search-prefix "../../zig-bootstrap/master/out/x86_64-linux-musl-native" -Dstatic-llvm -Dno-langref'
  abbr --add -g  zdeb ' set -lx ZIG_LIB_DIR lib; ../master/rel/bin/zig build -p deb -Doptimize=Debug --search-prefix "../../zig-bootstrap/master/out/x86_64-linux-musl-native" -Dstatic-llvm -Dno-langref'
  abbr --add -g  zbllvm ' CMAKE_GENERATOR=Ninja ./build x86_64-linux-musl native'
  abbr --add -g  zbsrel ' cmake -B buildrel -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="../../zig-bootstrap/master/out/host/" -GNinja && time cmake --build buildrel -j $(nproc)'
  abbr --add -g  zbrel ' set -lx ZIG_LIB_DIR lib; ./buildrel/stage3/bin/zig build -p rel -Doptimize=ReleaseSafe --search-prefix "../../zig-bootstrap/master/out/x86_64-linux-musl-native" -Dstatic-llvm -Dno-langref'
  abbr --add -g  zrel ' set -lx ZIG_LIB_DIR lib; ../master/rel/bin/zig build -p rel -Doptimize=ReleaseSafe --search-prefix "../../zig-bootstrap/master/out/x86_64-linux-musl-native" -Dstatic-llvm -Dno-langref'
  # Without zig-bootrap stage4 fails due to c++ abi failures and making sure it works boils down to same logic

  # Fetch Zig Release.
  # set ZIGVERSION "0.17.0"
  # curl -SsO "https://ziglang.org/download/$ZIGVERSION/zig-x86_64-linux-$ZIGVERSION.tar.xz.minisig"
  # curl -SsO "https://ziglang.org/download/$ZIGVERSION/zig-x86_64-linux-$ZIGVERSION.tar.xz"
  # minizign -V -P 'RWSGOq2NVecA2UPNdBUZykf1CCb147pkmdtYxgb3Ti+JO/wCYvhbAb/U' -m "zig-x86_64-linux-$ZIGVERSION.tar.xz"
  # tar -xf "https://ziglang.org/download/$ZIGVERSION/zig-x86_64-linux-$ZIGVERSION.tar.xz"

  # Using out of tree llvm builds from ~/.local/llvmdeb and ~/.local/llvmrel
  abbr --add -g  zbsdebllvmdeb ' cmake -B build -DCMAKE_BUILD_TYPE=Debug -DCMAKE_PREFIX_PATH="~/.local/llvmdeb" -GNinja && time cmake --build build -j $(nproc)'
  abbr --add -g  zbsdebllvmrel ' cmake -B build -DCMAKE_BUILD_TYPE=Debug -DCMAKE_PREFIX_PATH="~/.local/llvmrel" -GNinja && time cmake --build build -j $(nproc)'
  # Patching zig-bootstrap necessary to get stage4 working

  abbr --add -g        zd ' ./deb/stage3/bin/zig'
  abbr --add -g        zr ' ./rel/stage3/bin/zig'
  abbr --add -g        zn ' $HOME/dev/git/zi/zig/master/stage3/bin/zig'
  abbr --add -g   arocc ' {$HOME}/dev/git/zi/arocc/zig-out/bin/arocc'
  abbr --add -g  zigdebc ' {$HOME}/dev/git/zi/zig/debug/build/stage3/bin/zig'
  abbr --add -g  zigdeb ' {$HOME}/dev/git/zi/zig/debug/stage3/bin/zig'
  # abbr --add -g  zigstd ' {$HOME}/.local/appimages/nvim.appimage {$HOME}/dev/git/zi/zig/master/lib/std'
  abbr --add -g   zup1 ' ./build/stage3/bin/zig build update-zig1'
  abbr --add -g   zdoc ' cd {$HOME}/dev/git/zi/zig/master/buildrel/stage3/lib/zig/docs/'

  abbr --add -g  rmzigallcache ' rm -fr ./.zig-cache/ ./zig-cache/ ./zig-out/ "$HOME"/.cache/zig/'
  abbr --add -g  rmzigcacherec ' fd -t d -u "zig-out|zig-cache|.zig-cache" -x rm -fr {};'
  # abbr --add -g  duzigallcache "dust -e './zig-cache/|./.zig-cache/|./zig-out/|$HOME/.cache/zig/'"
  # abbr --add -g  duzigcacherec "dust -e 'zig-out|zig-cache|.zig-cache'"

  # SHENNANIGAN du-dust can not apply filters to only 1 PATH leading to unnecessary complexity
  # for combined recursive + global searches.
  # for example dust -e './zig-cache/|./.zig-cache/|./zig-out/' '$HOME/.cache/zig/'
  # would always apply the recursive filter to the list of PATHs
  abbr --add -g  duzigallcache 'dust ./zig-cache/ ./.zig-cache/ ./zig-out/ $HOME/.cache/zig/'
  abbr --add -g  duzigcacherec 'dust -e "zig-out|zig-cache|\.zig-cache" .'

  # firejail
  # abbr --add -g   nojail  ' firejail --noprofile'
  # abbr --add -g   njfoxPM ' firejail --noprofile firefox --ProfileManager'
  # abbr --add -g ffoxnoprofile ' firejail --noprofile firefox --profileManager'

  function mktmpdir -d "create tmp dir, if not existing"
    if test (count $argv) -eq 1
      if ! test -d "$argv[1]"
        echo "directory $argv[1] does not exist, creating.."
        mkdir "$argv[1]"
      end
    else
      echo "invalid argument number"
    end
    # echo "success mktmpdir"
  end
  function rmtmpdir -d "remove tmp dir, if not existing"
    if test (count $argv) -eq 1
      if test -d "$argv[1]"
        echo "directory $argv[1] does exist, deleting recursively.."
        rm -fr "$argv[1]"
      end
    else
      echo "invalid argument number"
    end
  end
  # function firejailNetWhiteList_fromtmpdir -d "tmpdir creation + deletion with spawning jailed process as 1. process, 2. name--net= and 3.--whitelist="
  #   if test (count $argv) -eq 3 -a (test (type -t) = "file")
  #     firejail "--net=$argv[2]" "--whitelist=$argv[3]" "$argv[1]"
  #   end
  # end

  function foxeth -d "sandboxing firefox + whitelist download dir"
    if test -e "$HOME/eth_device"
      cat "$HOME/eth_device" | read -l adapter_name && echo $adapter_name
      set TMP "$HOME/tmpf/fox" && mktmpdir "$TMP" && firejail --deterministic-shutdown --net=$adapter_name --whitelist=$TMP firefox --new-instance -P default && rmtmpdir "$TMP"
    else
      echo "no adapter_name in $HOME/eth_device"
    end
  end
  function sfoxeth -d "sandboxing firefox + private download dir"
    if test -e "$HOME/eth_device"
      cat "$HOME/eth_device" | read -l adapter_name && echo $adapter_name
      set TMP "$HOME/tmpf/sfox" && mktmpdir "$TMP" && firejail --deterministic-shutdown --net=$adapter_name --private=$TMP firefox --new-instance && rmtmpdir "$TMP"
    else
      echo "no adapter_name in $HOME/eth_device"
    end
  end
  function tbirdeth -d "sandboxing thunderbird + private download dir"
    if test -e "$HOME/eth_device"
      cat "$HOME/eth_device" | read -l adapter_name && echo $adapter_name
      set TMP "$HOME/tmpf/tbird" && mktmpdir "$TMP" && firejail --deterministic-shutdown --net=$adapter_name --whitelist=$TMP thunderbird --new-instance && rmtmpdir "$TMP"
    else
      echo "no adapter_name in $HOME/eth_device"
    end
  end
  # alias  schrometh='firejail --net=enp4s0 --private chromium duckduckgo.com'
  # alias schromwlan='firejail --net=wlan0 --private chromium duckduckgo.com'
  function foxwlan -d "sandboxing firefox + whitelist download dir"
    if test -e "$HOME/wlan_device"
      cat "$HOME/wlan_device" | read -l adapter_name && echo $adapter_name
      set TMP "$HOME/tmpf/fox" && mktmpdir "$TMP" && firejail --deterministic-shutdown --net=$adapter_name --whitelist=$TMP firefox --new-instance -P default && rmtmpdir "$TMP"
    else
      echo "no adapter_name in $HOME/wlan_device"
    end
  end
  function sfoxwlan -d "sandboxing firefox + private download dir"
    if test -e "$HOME/wlan_device"
      cat "$HOME/wlan_device" | read -l adapter_name && echo $adapter_name
      set TMP "$HOME/tmpf/sfox" && mktmpdir "$TMP" && firejail --deterministic-shutdown --net=$adapter_name --private=$TMP firefox --new-instance && rmtmpdir "$TMP"
    else
      echo "no adapter_name in $HOME/wlan_device"
    end
  end
  function tbirdwlan -d "sandboxing thunderbird + private download dir"
    if test -e "$HOME/wlan_device"
      cat "$HOME/wlan_device" | read -l adapter_name && echo $adapter_name
      set TMP "$HOME/tmpf/tbird" && mktmpdir "$TMP" && firejail --deterministic-shutdown --net=$adapter_name --whitelist=$TMP thunderbird --new-instance && rmtmpdir "$TMP"
    else
      echo "no adapter_name in $HOME/wlan_device"
    end
  end

  # rsync
  # --info=progress2
  abbr --add -g rsync_copy ' rsync -avz --progress -h'
  abbr --add -g rsync_move ' rsync -avz --progress -h --remove-source-files'
  abbr --add -g rsync_update ' rsync -avzu --progress -h'
  abbr --add -g rsync_synchronize ' rsync -avzu --delete --progress -h'
  abbr --add -g cpv ' rsync -pogbr -hhh --backup-dir=/tmp/rsync -e /dev/null --progress'

  # abbr --add -g du ' dust'
  abbr --add -g rgv ' rg --vimgrep --color always'
  abbr --add -g rgn ' rg --vimgrep'
  abbr --add -g rgp ' rg -p'

  function ccd -d "create dir and cd into it"
    if test (count $argv) -eq 1
      mkdir -p $argv[1] && cd $argv[1]
    else
      echo "invalid argument number"
    end
  end
  function mpvv -d "mpv video watch"
    if test (count $argv) -eq 1
      yt-dlp $argv[1] -o - | mpv - -force-seekable=yes
    else
      echo "invalid argument number"
    end
  end
  function makeWorkTree -d "create worktree into cwd from https url with ending .git"
    if test (count $argv) -eq 1
      set worktreesfolder (basename -s .git "$argv[1]")
      echo "$worktreesfolder"
      mkdir "$worktreesfolder"
      cd "$worktreesfolder"
      git clone --bare "$argv[1]" .bare
      # disable push on remote 'upstream': git remote set-url --push upstream no_push
      # disable push on remote 'http': git remote set-url --push upstream no_push
      # make sure git knows where the gitdir is
      echo "gitdir: ./.bare" > .git
      git worktree add master
    else
      echo "invalid argument number"
    end
  end
  function worktreeAddRemote -d "add remote branch to worktree"
    set --local CWD $(pwd)
    if test -f "$CWD/.git"
      echo "not in worktree"
      return
    end
    if test (count $argv) -eq 1
      git worktree add --track -b "$argv[2]" "$argv[2]" "$argv[1]/$argv[2]"
    else
      echo "invalid argument number"
    end
  end
  function resetToBranchAndCherryPickLastCommits -d "reset to branch argv1 and apply last argv2 commits (or revert)"
      git show-ref --quiet --branches $argv[1]; or begin; echo "no branch $argv[1]"; return 1; end
      string match -qr '^\d+$' -- $argv[2] and test $argv[2] -gt 0; or begin; echo "$argv[2] <= 0 or no number"; return 1; end
      set commits (git log HEAD~$argv[2]..HEAD --reverse --format="%H")
      test -n "$commits"; or begin; echo "empty commits"; return 1; end
      set original_head (git rev-parse HEAD)
      set prev_head (git rev-parse HEAD~$argv[2])
      git reset --hard $argv[1]; or return 1
      if not git cherry-pick $prev_head..$original_head
          echo "cherry-pick failed, reverting.."
          git cherry-pick --abort 2>/dev/null; or true
          git reset --hard $original_head
          return 1
      end
  end

  # Note: Other shells do not know what gpg server is currently attached to.
  # function startGpg -d "start gpg with ssh to workaround pinentry-tty bugs"
  #   gpgconf --launch "gpg-agent"
  #   set -gx GPG_TTY "$(tty)"
  #   set -gx SSH_AUTH_SOCK $(gpgconf --list-dirs agent-ssh-socket)
  #   # idea modify prompt, process name and title
  # end
  # function registerTty -d "register GPG_TTY"
  #   set -gx GPG_TTY "$(tty)"
  # end
  # function reconnectGpg -d "reconnect to gpg client to workaround pinentry-tty bugs"
  #   gpg-connect-agent updatestartuptty /bye >/dev/null
  # end
  # function stopGpg -d "stop gpg with ssh to workaround pinentry-tty bugs"
  #   set -e GPG_TTY
  #   set -e SSH_AUTH_SOCK
  #   # idea modify prompt, process name and title
  #   gpgconf --kill gpg-agent
  # end

  function reconnectGpg -d "fix gpg tty via setting GPG_TTY, SSH_AUTH_SOCK and gpg-connect-agent"
    # set -e GPG_TTY
    # set -e SSH_AUTH_SOCK
    # gpgconf --kill gpg-agent
    # gpgconf --launch "gpg-agent"
    set -gx GPG_TTY "$(tty)"
    set -gx SSH_AUTH_SOCK $(gpgconf --list-dirs agent-ssh-socket)
    gpg-connect-agent updatestartuptty /bye >/dev/null
  end

  function fixGpg -d "fix gpg tty via setting GPG_TTY and SSH_AUTH_SOCK"
    set -gx GPG_TTY "$(tty)"
    set -gx SSH_AUTH_SOCK $(gpgconf --list-dirs agent-ssh-socket)
  end

  function countDown -d "countdown in seconds shown as H:M:S"
      set start (math (date '+%s') + $argv[1])
      while test $start -ge (date +%s)
          set time (math $start - (date +%s))
          printf '%s\r' (date -u -d "@$time" +%H:%M:%S)
          sleep 0.1
      end
  end

  function stopWatch -d "stopwatch showing time running H:M:S since start"
      set start (date +%s)
      while true
          set time (math (date +%s) - $start)
          printf '%s\r' (date -u -d "@$time" +%H:%M:%S)
          sleep 0.1
      end
  end

  #=history
  # HISTCONTROL=ignorespace/ignoreboth
  # empty space before command prevents adding command to history
  # turn off history: fish --private
  # function fish_should_add_to_history
  #   # Never save hsort, ssort, or commands containing 'password'
  #   string match -qr '^(hsort|ssort)\b|password' -- $argv; and return 1
  #   return 0
  # end

end

# SHENNANIGAN
# putting shell scripts (stopped) into background, which ask for tty may break
# cpu usage thinking those jobs utilize 100% core usage.

# SHENNANIGAN
# there is no simple way to call gnu time to get resource usage and time

# SHENNANIGAN
# globbing behavior is unintuitive: Neither
# rm -fr test[1-3]
# rm -fr test[1-3]+
# rm -fr test[1-3]*
# works on dirs test/ test1/ test2/ test3/.
# One has to use for regex match with xargs or use find/fd.
