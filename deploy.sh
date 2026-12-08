#!/bin/bash
# Ship an update: commit all changes, push to main, GitHub Pages rebuilds automatically.
# Auth: uses the personal access token in ~/.git-token-readytimer (chmod 600) when present,
# passed as a request header so it is never written into .git/config.
set -e
cd ~/projects/ready-timer

git add -A
git -c user.name='Oliver' -c user.email='oliver@local' commit -m "update $(date +%F)" || echo 'nothing to commit'

TOKEN_FILE=$HOME/.git-token-readytimer
if [ -s "$TOKEN_FILE" ]; then
  TOKEN=$(cat "$TOKEN_FILE")
  git -c http.extraheader="AUTHORIZATION: basic $(printf 'x-access-token:%s' "$TOKEN" | base64 -w0)" \
      push origin master:main
  unset TOKEN
else
  echo "no token at $TOKEN_FILE - trying a normal push" >&2
  git push origin master:main
fi
