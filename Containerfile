ARG debver=13

FROM docker.io/library/debian:${debver}

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get -y install --no-install-recommends \
    wget ca-certificates nano less inetutils-ping iproute2 procps \
    libreadline-dev libevent-dev libssl-dev libsqlite3-dev procserv \
    python3-dev python3-numpy python3-numpy-dev python3-ply cython3 python3-nose2 \
    git build-essential \
 && rm -rf /var/lib/apt/lists /var/cache/apt

RUN mkdir /opt/epics
WORKDIR /opt/epics

ARG base=epics-base-7.0.10-spva-20260316

# libreadline-dev
RUN git clone --depth 1 --shallow-submodules \
    --branch ${base} \
    --recurse-submodules=modules/pvData \
    --recurse-submodules=modules/pvAccess \
    https://github.com/slac-epics/epics-base-tls epics-base \
 && make -C epics-base -j`nproc` \
 && make -C epics-base clean

ARG pvxs=pvxs-1.5.1-spva.20260423

# libevent-dev libssl-dev
RUN git clone --depth 1 --branch ${pvxs} https://github.com/slac-epics/pvxs-tls pvxs \
 && echo 'EPICS_BASE=$(TOP)/../epics-base' > pvxs/configure/RELEASE.local \
 && make -C pvxs -j`nproc` \
 && make -C pvxs clean

# python3-dev python3-numpy-dev cython3
ARG p4p=tls
RUN git clone --depth 1 --branch ${p4p} https://github.com/slac-epics/p4p-tls p4p \
 && echo 'EPICS_BASE=$(TOP)/../epics-base' > p4p/configure/RELEASE.local \
 && echo 'PVXS=$(TOP)/../pvxs' >> p4p/configure/RELEASE.local \
 && make -C p4p -j`nproc` PYTHON=python3 \
 && make -C p4p clean

# libsqlite3-dev
# pvData pvAccess (for benchmark only)
ARG cms=pvxs-cms-1.5.0-spva.20260518

RUN git clone --depth 1 --shallow-submodules \
    --branch ${cms} \
    --recursive \
    https://github.com/slac-epics/pvxs-cms cms \
 && echo 'EPICS_BASE=$(TOP)/../epics-base' > cms/configure/RELEASE.local \
 && echo 'PVXS=$(TOP)/../pvxs' >> cms/configure/RELEASE.local \
 && make -C cms -j`nproc` \
 && make -C cms clean

RUN for src in /opt/epics/*/bin/*/* ; \
    do ln -s $src /usr/local/bin/`basename $src` ; \
    done
