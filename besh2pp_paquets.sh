#!/usr/bin/env bash
# besh2++ : 120 paquets Ubuntu pour donner au langage des bibliothèques
# utilisables via son FFI (C / C++ / Rust) et des outils pour ses scripts.
# Usage : bash besh2pp_paquets.sh
# Un paquet introuvable est simplement signalé, le reste s'installe quand même.

PAQUETS=$(sed -n '/^#==DEBUT/,/^#==FIN/p' "$0" | grep -v '^#' | awk '{print $1}' | grep -v '^$')
sudo apt-get update
sudo apt-get install -y $PAQUETS || for p in $PAQUETS; do sudo apt-get install -y "$p" >/dev/null 2>&1 && echo "✓ $p" || echo "✗ $p (introuvable)"; done
echo "Terminé : $(echo "$PAQUETS" | wc -l) paquets demandés."
exit 0

#==DEBUT
# ── 1. Compilation et outils de base (pour nxc ffi build) ──
build-essential        # gcc, g++, make : compile les modules FFI C/C++
cmake                  # construit les bibliothèques C++ externes
ninja-build            # builds rapides, utilisé avec cmake/meson
meson                  # autre système de build courant
pkg-config             # trouve les chemins des bibliothèques installées
autoconf               # génère les scripts ./configure
automake               # génère les Makefile
libtool                # bibliothèques partagées .so portables
clang                  # compilateur C/C++ alternatif, meilleurs messages
lld                    # éditeur de liens rapide
llvm                   # base pour un futur backend natif de besh2++
gdb                    # débogueur : inspecter un module FFI qui plante
valgrind               # détecte les fuites mémoire dans le FFI
ccache                 # cache de compilation : rebuilds FFI instantanés
nasm                   # assembleur x86 : routines ultra-rapides
rustc                  # compilateur Rust (répare la section 6 de la démo)
cargo                  # gestionnaire de paquets Rust
# ── 2. Réseau et Internet ──
libcurl4-openssl-dev   # HTTP/HTTPS complet (étend net.get/post)
libssl-dev             # TLS, certificats, chiffrement OpenSSL
libnghttp2-dev         # HTTP/2
libwebsockets-dev      # WebSockets client et serveur
libzmq3-dev            # messagerie ZeroMQ entre processus et machines
libcares-dev           # résolution DNS asynchrone
libmicrohttpd-dev      # mini serveur HTTP embarqué
libssh2-1-dev          # SSH/SFTP depuis un script
libpcap-dev            # capture de paquets réseau
# ── 3. Cryptographie ──
libsodium-dev          # crypto moderne simple (signatures, chiffrement)
libgcrypt20-dev        # primitives crypto GnuPG
libargon2-dev          # hachage de mots de passe sécurisé
libsecp256k1-dev       # courbes elliptiques (signatures type Bitcoin)
libgpgme-dev           # signature/chiffrement GPG
# ── 4. Compression et archives ──
zlib1g-dev             # gzip/deflate
liblzma-dev            # xz
libzstd-dev            # zstd, très rapide
libbz2-dev             # bzip2
liblz4-dev             # lz4, ultra rapide
libbrotli-dev          # brotli (web)
libsnappy-dev          # snappy (bases de données)
libarchive-dev         # lit/écrit zip, tar, 7z, iso
# ── 5. Bases de données ──
libsqlite3-dev         # SQLite embarqué : base locale sans serveur
sqlite3                # outil SQLite en ligne de commande
libpq-dev              # client PostgreSQL
libmariadb-dev         # client MySQL/MariaDB
libhiredis-dev         # client Redis
liblmdb-dev            # base clé-valeur très rapide
libleveldb-dev         # base clé-valeur de Google
librocksdb-dev         # base clé-valeur haute performance
libmongoc-dev          # client MongoDB
# ── 6. Formats de données ──
libjson-c-dev          # JSON en C
libjansson-dev         # JSON en C (API simple)
nlohmann-json3-dev     # JSON en C++ moderne
libyaml-dev            # YAML
libxml2-dev            # XML / HTML
libxslt1-dev           # transformations XSLT
libtomlplusplus-dev    # TOML (fichiers de config)
libmsgpack-cxx-dev     # MessagePack binaire compact
libprotobuf-dev        # Protocol Buffers
protobuf-compiler      # compilateur .proto
libpcre2-dev           # expressions régulières compatibles Perl
libonig-dev            # regex Oniguruma (Unicode complet)
# ── 7. Texte, terminal et langues ──
libicu-dev             # Unicode, tri et dates selon la langue
libreadline-dev        # historique et édition de ligne pour le REPL nx>
libncurses-dev         # interfaces texte plein écran (TUI)
libhunspell-dev        # correcteur orthographique
# ── 8. Maths et calcul scientifique ──
libgmp-dev             # entiers de taille illimitée
libmpfr-dev            # flottants haute précision
libopenblas-dev        # algèbre linéaire optimisée
liblapack-dev          # systèmes d'équations, matrices
libfftw3-dev           # transformée de Fourier rapide
libgsl-dev             # bibliothèque scientifique GNU
libeigen3-dev          # matrices C++ (header-only)
libboost-all-dev       # énorme boîte à outils C++
libtbb-dev             # parallélisme multi-cœurs (Intel TBB)
libomp-dev             # OpenMP pour clang
# ── 9. Images et vidéo ──
libpng-dev             # PNG
libjpeg-dev            # JPEG
libwebp-dev            # WebP
libtiff-dev            # TIFF
libgif-dev             # GIF
libvips-dev            # traitement d'images très rapide
libopencv-dev          # vision par ordinateur (étend ton module vision C++)
libavcodec-dev         # codecs vidéo/audio FFmpeg
libavformat-dev        # conteneurs vidéo (mp4, mkv…)
libswscale-dev         # redimensionnement vidéo
ffmpeg                 # outil vidéo en ligne de commande
imagemagick            # conversion d'images en ligne de commande
libcairo2-dev          # dessin vectoriel 2D, export PNG/PDF/SVG
libfreetype-dev        # rendu de polices
libharfbuzz-dev        # mise en forme de texte (toutes langues)
# ── 10. Audio ──
libsndfile1-dev        # lecture/écriture wav, flac, ogg
libasound2-dev         # son ALSA
libpulse-dev           # son PulseAudio
portaudio19-dev        # audio multiplateforme temps réel
libopus-dev            # codec voix Opus
# ── 11. Graphisme et fenêtres ──
libsdl2-dev            # fenêtres, jeux, manettes
libglfw3-dev           # fenêtres OpenGL
libgl-dev              # OpenGL
libvulkan-dev          # Vulkan (GPU moderne)
libgtk-3-dev           # applications de bureau GTK
# ── 12. Système et bas niveau ──
libuv1-dev             # boucle d'événements async (celle de Node)
libevent-dev           # événements réseau asynchrones
libsystemd-dev         # journaux et services systemd
libudev-dev            # détection de périphériques
libusb-1.0-0-dev       # accès USB direct
libcap-dev             # capacités Linux (privilèges fins)
libseccomp-dev         # bac à sable : renforce l'isolation des effets
libdbus-1-dev          # communication avec le bureau (D-Bus)
libbpf-dev             # eBPF : observer le noyau
libfuse3-dev           # créer ses propres systèmes de fichiers
libgit2-dev            # Git directement depuis le langage
# ── 13. Outils pour les scripts besh2++ ──
git                    # versionner tes projets .nx
curl                   # requis par net.get/post
jq                     # manipuler du JSON en ligne de commande
ripgrep                # recherche ultra rapide dans les fichiers
fd-find                # find moderne et rapide
shellcheck             # comparer avec les erreurs Bash classiques
inotify-tools          # surveiller des fichiers (relancer un script au changement)
tesseract-ocr          # reconnaissance de texte dans les images
libtesseract-dev       # OCR via FFI
pandoc                 # conversion de documents (md, html, pdf, docx)
#==FIN
