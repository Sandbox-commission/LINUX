#!/usr/bin/env bash
$version_0_0_1
#How to handle ZOMBIE/GHOST processes
$1. Ghost processes” usually means processes that appear to be gone (no parent, zombie, or hung I/O) but still show up in ps or top.

ps -ef | grep defunct
ps aux | grep Z

#If the STAT column shows Z or <defunct>, it’s a zombie:
#The process has finished execution but its parent hasn’t read its exit status.
#It uses no CPU or memory and can’t be “killed.”

#If you see ordinary processes stuck in D (uninterruptible I/O sleep):

ps -eo pid,ppid,state,cmd | grep D

#those are usually hung I/O processes (bad disk/NFS).

$2. Handle zombies
#Find the parent PID (PPID):
ps -o pid,ppid,stat,cmd | grep defunct

#Kill or restart the parent:
sudo kill -HUP <parent_pid>

#If that fails:
sudo systemctl restart <service_name>

#As a last resort, if the parent is init or systemd, the zombie will disappear automatically when systemd collects it. You can also trigger a cleanup with:
sudo killall5 -18

$3. Handle hung (D-state) processes
#These can’t be killed normally because they’re stuck in kernel I/O.
#Typical causes: bad disks, stale NFS mounts, or hardware I/O errors.

#Try to unmount or reset the device:
sudo umount -f <mountpoint>
sudo systemctl restart nfs-client.target  # if NFS

#After fixing the I/O problem, the kernel will usually release them.
#Only if the process remains and the device is stable:
sudo kill -9 <pid>
#(May still appear until the kernel thread returns.)

$4. If many ghosts remain
#To list all zombie and uninterruptible tasks:
ps -eo pid,stat,cmd | egrep 'Z|D'

#To try to reap zombies whose parents are gone:
sudo killall -HUP $(ps -eo ppid=,stat= | awk '$2=="Z"{print $1}' | sort -u)

$5. Prevent recurrence
#Fix underlying I/O errors (dmesg or journalctl -k for disk/NFS messages).
#Ensure services use proper signal handling (so parents reap children).
#Keep kernel and drivers up to date.


