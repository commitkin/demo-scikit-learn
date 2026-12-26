#!/bin/sh
set -eu
cp -R /opt/gitlinks/. .
# Limit the build to a portable baseline and the runner's memory budget.
sed -i '/^\[tool.meson-python.args\]$/a setup = ["-Doptimization=0", "-Dcpu-dispatch=none", "-Ddisable-highway=true", "-Ddisable-svml=true", "-Ddisable-intel-sort=true", "-Dblas=openblas", "-Dlapack=openblas", "-Dstrip=true"]\ncompile = ["-j2"]' pyproject.toml
