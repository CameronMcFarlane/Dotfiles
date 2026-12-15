#!/bin/bash

SESSION="main"

tmux has-session -t $SESSION 2>/dev/null

if [ $? != 0 ]; then
  tmux new-session -d -s $SESSION -n "home" -c "$HOME"
  tmux new-window -t $SESSION -n "dev" -c "$HOME/dev"
  tmux select-window -t $SESSION:home
fi

tmux attach-session -t $SESSION

