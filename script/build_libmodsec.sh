
cd `dirname "$0"`
cd ..
PREFIX=`pwd`
cd src


if [ ! -d yajl-2.1.0 ]; then
    ../script/build_yajl.sh
    cd src
fi


if [ ! -d ModSecurity ]; then
    git clone https://github.com/SpiderLabs/ModSecurity
fi
cd ModSecurity
git reset --hard
git checkout -b v3/master origin/v3/master
git pull
git checkout v3.0.19

export PATH=/home/build/tools/bin/:$PATH
# aclocal under /home/build/tools does not search /usr/share/aclocal, so
# pkg.m4 is missed, PKG_CONFIG ends up empty and lua.h under
# include/luajit-2.1 is never found.
if [ -f /usr/share/aclocal/pkg.m4 ]; then
    export ACLOCAL_PATH=/usr/share/aclocal${ACLOCAL_PATH:+:$ACLOCAL_PATH}
fi
sh build.sh
rm -rf others/mbedtls
git submodule update --init --recursive
CPPFLAGS="-fPIC $CPPFLAGS" ./configure --with-yajl=$PREFIX --with-maxmind=$PREFIX --disable-shared --enable-static --with-pcre2=$PREFIX --with-curl=$PREFIX --with-libxml=$PREFIX --with-lmdb=$PREFIX --with-lua=$PREFIX --disable-examples
if [ "$(uname -s)" = "FreeBSD" ] ; then
    gmake -j$(nproc)
else
    make -j$(nproc)
fi

cp -r headers/modsecurity ../../include/
cp src/.libs/libmodsecurity.a ../../lib/


