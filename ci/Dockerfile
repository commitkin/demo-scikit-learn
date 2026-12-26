FROM python:3.12-slim-bookworm@sha256:632b142d1919e68b62ff253ce73cec78dc0ea7ae7809f096f50e36311ac3d0b2
ENV SKLEARN_WARNINGS_AS_ERRORS=1 OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 SOURCE_DATE_EPOCH=1700000000 PYTHONHASHSEED=0 PIP_DISABLE_PIP_VERSION_CHECK=1
RUN sed -i 's|http://deb.debian.org|https://deb.debian.org|g' /etc/apt/sources.list.d/debian.sources && apt-get update && apt-get install -y --no-install-recommends gcc g++ pkg-config libopenblas-dev ca-certificates curl && rm -rf /var/lib/apt/lists/*
COPY requirements.txt ci/build.txt /opt/pins/
RUN pip download --no-cache-dir --only-binary=:all: --require-hashes -r /opt/pins/requirements.txt -r /opt/pins/build.txt -d /opt/commitkin/wheels && pip install --no-cache-dir --no-index --find-links=/opt/commitkin/wheels --require-hashes -r /opt/pins/requirements.txt -r /opt/pins/build.txt
COPY ci/gitlinks.txt /opt/
RUN set -eu; while read -r path sha url digest; do curl --retry 3 -fsSL "$url" -o /tmp/module.tar.gz; echo "$digest  /tmp/module.tar.gz" | sha256sum -c -; mkdir -p "/opt/gitlinks/$path"; tar xzf /tmp/module.tar.gz --strip-components=1 -C "/opt/gitlinks/$path"; done < /opt/gitlinks.txt; rm /tmp/module.tar.gz
COPY meson.build /opt/src/
COPY sklearn /opt/src/sklearn/
RUN cd /opt/src && meson setup /opt/build -Dbuildtype=release -Doptimization=0 && ninja -j 4 -C /opt/build && cd /opt/build && find sklearn -name '*.so' ! -name '_gradient_boosting.*' -exec cp --parents {} /opt/src/ \;
COPY ci/producer.sh /opt/producer.sh
ENV PIP_CONFIG_SETTINGS=build-dir=build
COPY ci/patchelf.txt /opt/pins/
RUN pip download --no-cache-dir --only-binary=:all: --require-hashes -r /opt/pins/patchelf.txt -d /opt/commitkin/wheels
