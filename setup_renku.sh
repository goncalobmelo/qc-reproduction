#!/bin/bash
set -e

export LD_LIBRARY_PATH=/layers/paketo-buildpacks_cpython/cpython/lib:$LD_LIBRARY_PATH

VENV=/home/renku/work/.venv
if [ ! -x "$VENV/bin/python" ]; then
  /layers/paketo-buildpacks_cpython/cpython/bin/python3 -m venv "$VENV"
fi
export PATH="$VENV/bin:$PATH"

pip install "setuptools<81"
grep -v -E "^(labmaze|dm_control)==" requirements.txt > requirements-renku.txt
pip install --no-deps -r requirements-renku.txt
pip install --no-deps dm_control==1.0.28
python -c "import ogbench, jax; print(jax.devices())"
