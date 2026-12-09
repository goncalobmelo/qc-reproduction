#!/bin/bash
set -e

OFFLINE_STEPS=${OFFLINE_STEPS:-1000000}
ONLINE_STEPS=${ONLINE_STEPS:-1000000}
SAVE_INTERVAL=${SAVE_INTERVAL:-100000}
RUN_GROUP=${RUN_GROUP:-E06_QCFQL_h5}
SEED=${SEED:-0}
PUSH_EVERY=${PUSH_EVERY:-1800}
HORIZON=${HORIZON:-5}

bash setup_renku.sh
export PATH=/home/renku/work/.venv/bin:$PATH
export LD_LIBRARY_PATH=/layers/paketo-buildpacks_cpython/cpython/lib:$LD_LIBRARY_PATH

git config user.email "goncalo.pereirabaptistademelo@uzh.ch"
git config user.name "Goncalo (Renku job)"
git remote set-url origin \
  https://x-access-token:${GITHUB_TOKEN}@github.com/goncalobmelo/qc-reproduction.git

push_results() {
  while true; do
    sleep $PUSH_EVERY
    git add -f $(find exp -name "*.csv" -o -name "flags.json") 2>/dev/null || true
    git commit -m "results $(date -u +%Y-%m-%dT%H:%M)" 2>/dev/null || true
    git push 2>/dev/null || true
  done
}
push_results &
PUSH_PID=$!

WANDB_MODE=disabled XLA_PYTHON_CLIENT_PREALLOCATE=false MUJOCO_GL=disable \
  python main.py --run_group=$RUN_GROUP \
  --env_name=cube-triple-play-singletask-task3-v0 \
  --sparse=False \
  --offline_steps=$OFFLINE_STEPS --online_steps=$ONLINE_STEPS \
  --agent.alpha=100 --horizon_length=$HORIZON \
  --seed=$SEED --save_interval=$SAVE_INTERVAL

kill $PUSH_PID 2>/dev/null || true
git add -f $(find exp -name "*.csv" -o -name "flags.json")
git commit -m "final results $RUN_GROUP seed$SEED" || true
git push
