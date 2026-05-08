# To refresh, copy the Digest from
# `docker buildx imagetools inspect cgr.dev/chainguard/wolfi-base:latest`
ARG WOLFI_BASE=cgr.dev/chainguard/wolfi-base@sha256:3258be472764337fd13095bcbb3182da170243b5819fd67ad4c0754590588b31

FROM ${WOLFI_BASE} AS builder

ENV LUA_VER="5.4.8"
ENV LUA_CHECKSUM="4f18ddae154e793e46eeab727c59ef1c0c0c2b744e7b94219710d76f530629ae"
ENV LUAROCKS_VER="3.12.0"

RUN apk add --no-cache build-base ca-certificates curl unzip git

RUN curl -R -O -L http://www.lua.org/ftp/lua-${LUA_VER}.tar.gz && \
    [ "$(sha256sum lua-${LUA_VER}.tar.gz | cut -d' ' -f1)" = "${LUA_CHECKSUM}" ] && \
    tar -zxf lua-${LUA_VER}.tar.gz && \
    cd lua-${LUA_VER} && \
    make all install && \
    cd .. && \
    rm -rf lua-${LUA_VER} lua-${LUA_VER}.tar.gz

RUN curl -R -O -L https://luarocks.org/releases/luarocks-${LUAROCKS_VER}.tar.gz && \
    tar -zxpf luarocks-${LUAROCKS_VER}.tar.gz && \
    cd luarocks-${LUAROCKS_VER} && \
    ./configure && make && make install && \
    cd .. && \
    rm -rf luarocks-${LUAROCKS_VER} luarocks-${LUAROCKS_VER}.tar.gz

RUN luarocks install busted && \
    luarocks install alt-getopt && \
    luarocks install moonscript && \
    luarocks install date && \
    luarocks install lua-tz && \
    luarocks install luatz


FROM ${WOLFI_BASE}

# bash for the moon shebang's /usr/bin/env, coreutils for realpath used in
# run.moon, jq for verbose JSON output, perl to unskip pending tests, tzdata
# for luatz/lua-tz.
RUN apk add --no-cache bash coreutils jq perl tzdata

COPY --from=builder /usr/local /usr/local

COPY . /opt/test-runner
WORKDIR /opt/test-runner
ENTRYPOINT ["/opt/test-runner/bin/run.moon"]
