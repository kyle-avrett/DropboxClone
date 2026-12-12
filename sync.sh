#!/bin/bash


# catch ctrl+c
trap "exit" INT


# font codes
bold=$(tput bold)
normal=$(tput sgr0)


# config
case $1 in
    home)   HOSTNAME="upsurge-consulting.local" ;;
    remote) HOSTNAME="upsurge-consulting" ;;
    *)      echo "Usage: sync.sh [home|remote] [push|pull]"; exit 1 ;;
esac

case $2 in
    push|pull) CMD=$2 ;;
    *)         echo "Usage: sync.sh [home|remote] [push|pull]"; exit 1 ;;
esac

REMOTE=$HOSTNAME:/home/ansible/DropboxClone
RSYNC_ARGS="-azuhr --info=progress2 --delete-before"

GLOBAL="DropboxClone/platforms/_global/"
GLOBAL_MANIFEST=~/DropboxClone/sync-global.txt

LOCAL="DropboxClone/platforms/$(hostname)"
LOCAL_MANIFEST=~/DropboxClone/sync-local.txt


# create locations
mkdir -p ~/$GLOBAL
mkdir -p ~/$LOCAL


# push
if [ $CMD == 'push' ]; then
    # pre-push
    echo "${bold}> pre-push - global${normal}"
    rsync $RSYNC_ARGS --files-from=$GLOBAL_MANIFEST ~/ ~/$GLOBAL
    echo "${bold}> pre-push - local${normal}"
    rsync $RSYNC_ARGS --files-from=$LOCAL_MANIFEST  ~/ ~/$LOCAL

    # pre-push - integration
    echo "${bold}> pre-push - integration${normal}"
    pacman -Qqen > ~/$LOCAL/packages.txt
    pacman -Qqem > ~/$LOCAL/packages_aur.txt

    # sync
    echo "${bold}> sync${normal}"
    rsync $RSYNC_ARGS ~/DropboxClone/ $REMOTE


# pull
elif [ $CMD == 'pull' ]; then
    # sync
    echo "${bold}> sync${normal}"
    rsync $RSYNC_ARGS $REMOTE/ ~/DropboxClone/

    # post-pull
    echo "${bold}> post-pull - global${normal}"
    rsync $RSYNC_ARGS --files-from=$GLOBAL_MANIFEST ~/$GLOBAL/ ~/
    echo "${bold}> post-pull - local${normal}"
    rsync $RSYNC_ARGS --files-from=$LOCAL_MANIFEST  ~/$LOCAL/ ~/

    # post-pull - integration
    echo "${bold}> post-pull - integration${normal}"
    killall xbindkeys && xbindkeys
    chmod 700 ~/.ssh
    find ~/.ssh/keys -type f ! -name '*.pub' -exec chmod 600 {} +
    find ~/.ssh/keys -type f   -name '*.pub' -exec chmod 644 {} +
    find ~/.ssh/keys -type d                 -exec chmod 700 {} +
fi
