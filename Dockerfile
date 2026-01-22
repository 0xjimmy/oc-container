FROM archlinux:base

ARG UID=1000
ARG GID=1000
ARG USER=opencode

ENV LANG=C.UTF-8

# Base deps for building AUR packages + runtime requirements.
RUN pacman -Syu --noconfirm --needed \
    base-devel \
    ca-certificates \
    curl \
    git \
    github-cli \
    openssh \
    sudo \
    && pacman -Scc --noconfirm || true

RUN groupadd -g "${GID}" "${USER}" \
  && useradd -m -u "${UID}" -g "${GID}" -s /bin/bash "${USER}" \
  && echo "${USER} ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/${USER}" \
  && chmod 0440 "/etc/sudoers.d/${USER}"

USER ${USER}
WORKDIR /home/${USER}

# Install an AUR helper (yay) then install opencode-bin.
RUN git clone https://aur.archlinux.org/yay.git /tmp/yay \
  && cd /tmp/yay \
  && makepkg -si --noconfirm \
  && rm -rf /tmp/yay \
  && yay -S --noconfirm --needed opencode-bin \
  && rm -rf /home/${USER}/.cache/yay

USER root
COPY entrypoint.sh /usr/local/bin/opencode-entrypoint
RUN chmod 0755 /usr/local/bin/opencode-entrypoint

USER ${USER}
WORKDIR /home/${USER}

EXPOSE 4096
ENTRYPOINT ["/usr/local/bin/opencode-entrypoint"]
