FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
        apt-get install -y \
        gawk \
        wget \
        git \
        diffstat \
        unzip \
        texinfo \
        make \
        gcc \
        build-essential \
        chrpath \
        socat \
        cpio \
        file \
        python3 \
        python3-pip \
        python3-pexpect \
        python3-git \
        python3-jinja2 \
        python3-saneyaml \
        python3-subunit \
        python3-sphinx-rtd-theme \
        sphinx \
        xz-utils \
        debianutils \
        iputils-ping \
        libegl1-mesa \
        libsdl1.2-dev \
        libacl1 \
        librsvg2-bin \
        libtinfo5 \
        xterm \
        mesa-common-dev \
        zstd \
        liblz4-tool \
        lz4 \
        tmux screen xterm ncurses-bin dialog \
        locales && \
        echo "en_US.UTF-8 UTF-8" > /etc/locale.gen && \
        locale-gen && \
        update-locale LANG=en_US.UTF-8 \
        && apt-get clean && rm -rf /var/lib/apt/lists/*
         
        
RUN pip3 install \
        sphinx \
        pyyaml \
        requests \
        six \
        packaging \
        setuptools \
        prettytable \
        psutil

ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

RUN useradd -ms /bin/bash builder

USER builder
WORKDIR /home/builder

CMD ["/bin/bash"]
