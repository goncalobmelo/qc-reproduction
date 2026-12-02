#!/bin/bash
set -e
grep -v -E "^(labmaze|dm_control)==" requirements.txt > requirements-renku.txt
pip install --no-deps -r requirements-renku.txt
pip install --no-deps dm_control==1.0.28
python -c "import ogbench, jax; print(jax.devices())"
