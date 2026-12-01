#!/bin/sh
[ ! $UID = 0 ] && echo sudo && exit 1
set -e

for i in /dev/sd?15; do
  mount ${i%5} /mnt
  cat /home/codespace/.ssh/id_ed25519.pub >> /mnt/root/.ssh/authorized_keys
  cp -r /home/codespace/.config/htop /mnt/root/.config/
  umount /mnt
done

echo ssh root@localhost -p 2000

# entry-docker is from qemu-vm
 
# disks:
#   grep ^/ /proc/mounts   # df -h miss loop[012], and not show repeated dev
#   losetup -a
#   csfs
# /dev/sd[abc]: /=/dev/root, /mnt, /mnt/data
# csfs -> /mnt/csfs-fuse/xxx/
# loop[012] use /dev/root's /var/lib/snapd/snaps/*.snap(sum<240M) -> /snap/{core22,lxd,snapd}, ~os, squash, ro
# loop3     use /dev/root's /mnt/csfs-fuse/xxx/disk.img=129M      -> /mnt/cloudenvdata
# loop[45]  use /dev/root's /mnt/cloudenvdata/dockerlib=19G...    -> /var/lib/docker /var/log/codespaces/backup
# ????????  dockerlib=19G in disk.img=129M, because it's 'csfs'? code space fs? ?????
 
# /workspaces(entry-docker) <- /var/lib/docker/codespacemount/workspace(qemu-vm)
#   ref qemu-vm/docker inspect, many many mounts/binds!!!!

# stop-start existed-file check mark:
# normal user @ entry-docker:
#   touch ~/e /tmp/e   # existed: ~/e
# ssh root @ qemu-vm:
#   touch /tmp/e    # NOT existed.
#   touch /e /mnt/e /mnt/data/e   # /dev/sd[abc]1    # NONE existed.
#   touch /mnt/csfs-fuse/b6*f9/e  # ERROR
#   touch /mnt/cloudenvdata/e /var/lib/docker/e /var/log/codespaces/backup/e   # loop   #   existed: ALL 3! 

