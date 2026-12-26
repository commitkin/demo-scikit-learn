#!/bin/sh
set -eu
# Only reuse unrelated extensions built from the same scikit-learn checkout.
root=$PWD
(cd /opt/build && find sklearn -name '*.so' ! -path "sklearn/ensemble/_gradient_boosting.*" -exec cp --parents '{}' "$root/" ';')
source=sklearn/ensemble/_gradient_boosting.pyx
target=sklearn/ensemble/_gradient_boosting$(python -c 'import sysconfig; print(sysconfig.get_config_var("EXT_SUFFIX"))')
test ! -e "$target"
cython -3 -X boundscheck=False -X wraparound=False -X initializedcheck=False -X nonecheck=False -X cdivision=True -X profile=False -X freethreading_compatible=True --shared=sklearn._cyutility --include-dir /opt/build "$source" -o /tmp/gradient.c
gcc -shared -fPIC -O0 -std=c11 -I"$(python -c 'import numpy; print(numpy.get_include())')" -I"$(python -c 'import sysconfig; print(sysconfig.get_path("include"))')" /tmp/gradient.c -o "$target" -lm
sha256sum "$source" "$target"
python -c 'import pathlib, sys, numpy, sklearn, sklearn.ensemble._gradient_boosting as gb
print("NumPy", numpy.__version__, numpy.__file__)
print("scikit-learn", sklearn.__version__, gb.__file__)
assert pathlib.Path(numpy.__file__).is_relative_to(sys.prefix)
assert pathlib.Path(gb.__file__).samefile(sys.argv[1])' "$target"
