FROM archlinux:base-devel
RUN ln -sf /usr/share/zoneinfo/Asia/Shanghai /etc/localtime
RUN date
RUN echo "[multilib]" >> /etc/pacman.conf
RUN echo 'Include = /etc/pacman.d/mirrorlist' >> /etc/pacman.conf
RUN echo "[archlinuxcn]" >> /etc/pacman.conf
# RUN echo 'Server = https://mirrors.ustc.edu.cn/archlinuxcn/$arch' >> /etc/pacman.conf
RUN echo 'Server = https://repo.archlinuxcn.org/$arch' >> /etc/pacman.conf
RUN useradd -m -p 123456 packer
RUN pacman -Syu --noconfirm
RUN pacman-key --init
RUN pacman -Sy archlinux-keyring --noconfirm
RUN pacman -S archlinuxcn-keyring --noconfirm
RUN pacman -S base-devel git  --noconfirm
RUN pacman -S sudo wget jq paru nushell tree --noconfirm
RUN echo 'packer ALL=(ALL) NOPASSWD: ALL' >> /etc/sudoers
COPY entrypoint.nu /entrypoint.nu
ENTRYPOINT ["/entrypoint.nu"]
