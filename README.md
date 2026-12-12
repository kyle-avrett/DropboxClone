# DropboxClone

A linux bash script to mimic the functionality of Dropbox using rsync and ssh

## Quickstart

```sh
git clone git@github.com:kyle-avrett/DropboxClone.git
cd DropboxClone

# change the HOSTNAME in ./sync.sh

alias dropbox='./sync.sh'
dropbox [home|remote] [push|pull]
```
