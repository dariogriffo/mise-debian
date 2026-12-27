FROM debian:bookworm

ARG mise_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG MISE_RELEASE
ARG MISE_DEPENDS

RUN mkdir -p /output/usr/bin
RUN mkdir -p /output/usr/lib/mise
RUN mkdir -p /output/usr/share/doc/mise
RUN mkdir -p /output/usr/share/man/man1
RUN mkdir -p /output/usr/share/bash-completion/completions
RUN mkdir -p /output/usr/share/zsh/vendor-completions
RUN mkdir -p /output/usr/share/fish/vendor_completions.d
RUN mkdir -p /output/DEBIAN

COPY ${MISE_RELEASE}/mise/bin/mise /output/usr/bin/mise

# Same file as upstream's own .deb: its presence turns off "mise self-update"
# (and self_update.auto) and makes mise print this apt command instead.
COPY debian/mise-self-update-instructions.toml /output/usr/lib/mise/

# Man page from the release tarball, as in upstream's .deb.
COPY ${MISE_RELEASE}/mise/man/man1/mise.1 /output/usr/share/man/man1/mise.1
RUN gzip -9n /output/usr/share/man/man1/mise.1

# Completions from upstream's tree at the tag (downloaded by build_debian.sh).
# zsh: Debian's and Ubuntu's zsh only search vendor-completions, not
# /usr/share/zsh/site-functions where upstream's .deb puts _mise.
COPY completions/mise.bash /output/usr/share/bash-completion/completions/mise
COPY completions/_mise /output/usr/share/zsh/vendor-completions/_mise
COPY completions/mise.fish /output/usr/share/fish/vendor_completions.d/mise.fish

COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/mise/
COPY output/changelog.Debian /output/usr/share/doc/mise/
COPY output/README.md /output/usr/share/doc/mise/

# COPY keeps the host's file modes; normalise them (a 002 umask would leave
# group-writable files), then restore the executables.
RUN chmod -R u=rwX,go=rX /output \
 && chmod 755 /output/usr/bin/mise /output/DEBIAN/postinst

RUN sed -i "s/FULL_VERSION/$FULL_VERSION/" /output/usr/share/doc/mise/changelog.Debian
RUN sed -i "s/mise_VERSION/$mise_VERSION/" /output/DEBIAN/control
RUN sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control
RUN sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control
RUN sed -i "s/MISE_DEPENDS/$MISE_DEPENDS/" /output/DEBIAN/control
# Never ship an empty Depends.
RUN sed -i '/^Depends:[[:space:]]*$/d' /output/DEBIAN/control

RUN dpkg-deb -Zxz --build /output /mise_${FULL_VERSION}.deb
