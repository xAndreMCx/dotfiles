#!/usr/bin/env fish
# Copies 10-hardening.conf into /etc/ssh and reloads sshd.
# Run as your normal user; it asks for sudo when needed.
#
# Deliberately not managed by Bombadil: a symlink from /etc into a home folder
# would let anything running as this user change sshd's settings without sudo.

set -g src (path dirname (path resolve (status filename)))/10-hardening.conf
set -g dst /etc/ssh/sshd_config.d/10-hardening.conf
set -g had_old no

function undo
    echo "PROBLEM: $argv. Putting the previous settings back."
    if test $had_old = yes
        sudo mv -f $dst.bak $dst
    else
        sudo rm -f $dst
    end
    or echo "Could not restore $dst, fix it by hand before closing this session."
    systemctl is-active --quiet sshd; and sudo systemctl reload sshd
    exit 1
end

if not test -s $src
    echo "Missing or empty: $src"
    exit 1
end

if cmp -s $src $dst
    echo "Already up to date."
    exit 0
end

# These settings turn passwords off, so a key has to be in place first.
if not test -s ~/.ssh/authorized_keys
    echo "No keys in ~/.ssh/authorized_keys: you could not log in. Nothing changed."
    exit 1
end

diff -uN $dst $src
read -P "Apply this? [y/N] " answer
if test "$answer" != y
    echo "Nothing changed."
    exit 0
end

if test -e $dst
    if not sudo cp -a $dst $dst.bak
        echo "Could not make a backup. Nothing changed."
        exit 1
    end
    set had_old yes
end

sudo install -o root -g root -m 644 $src $dst; or undo "could not copy the file"
sudo sshd -t; or undo "sshd rejected the config"

if systemctl is-active --quiet sshd
    set -l port (sudo sshd -T | string match -rig '^port (\d+)$')[1]
    test -n "$port"; or undo "could not read the port"
    sudo systemctl reload sshd; or undo "sshd did not reload"
    sleep 1
    test -n "$(ss -tlnH "sport = :$port")"; or undo "sshd is not listening on port $port"
    echo "OK: sshd is listening on port $port."
    echo "Keep this session open until a new login works."
else
    echo "OK: installed, but sshd is not running. Start it with: sudo systemctl enable --now sshd"
end

test $had_old = yes; and sudo rm -f $dst.bak
exit 0
