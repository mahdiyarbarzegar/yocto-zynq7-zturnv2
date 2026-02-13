IMAGE_FSTYPES = " tar.gz cpio cpio.gz wic.gz wic.bmap"

IMAGE_INSTALL:append = " \
    packagegroup-networking-stack \
    dnf \
    bmaptool \
    nfs-utils \
    iperf3 \
    bash \
    bash-completion \
    libdnf \
"

# Install Open SSH Libraries & Tools
IMAGE_INSTALL:append = " \
    openssh-keygen \
    openssh-scp \
    openssh-ssh \
    openssh-sshd \
    openssh \
"

IMAGE_INSTALL:append = " \
    sysflash \
"
