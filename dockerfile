FROM ubuntu:26.04

RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        wget \
        locales \
        lib32gcc-s1 \
        libstdc++6 \
        libvorbisfile3 \
    && locale-gen en_US.UTF-8 \
    && rm -rf /var/lib/apt/lists/* /usr/bin/pebble

RUN userdel -r ubuntu 2>/dev/null || true

RUN groupadd -g 1000 starbound \
    && useradd -m -u 1000 starbound -g starbound

RUN install -d -o starbound -g starbound /starbound /steamcmd

COPY --chown=starbound:starbound --chmod=755 install.sh /steamcmd/install.sh

VOLUME ["/starbound"]

USER starbound:starbound

RUN cd /steamcmd \
    && wget https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz \
    && tar -zxf steamcmd_linux.tar.gz \
    && rm steamcmd_linux.tar.gz \
    && chmod u+x ./steamcmd.sh \
    && { ./steamcmd.sh +quit || ./steamcmd.sh +quit; }

# steamcmd asks for this locale and warns when it is missing
ENV LANG=en_US.UTF-8

ENTRYPOINT ["/steamcmd/install.sh"]
