# Git Workflow

## Remotes
- `origin` → local turtlebean server (canonical)
- `github` → public mirror at github.com/gettimothy/Croquet64SDK

## Daily workflow
```bash
# After Squot commits in Squeak:
git push origin master   # always push to local server first
git push github master   # push to GitHub when ready to share
```

## SSH agent (run once per terminal session)
```bash
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/git-server
```
