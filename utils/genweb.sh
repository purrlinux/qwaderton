#!/bin/sh

die() {
    printf '%s\n' "$1" >&2
    exit 1
}

[ -d web ] || die "Please run genweb.sh from repository root"

if [ ! -d bin ]; then
    mkdir bin || die "Cannot create bin"
    git clone https://github.com/karlb/smu bin/smu
fi
[ -e bin/smu/smu ] || (cd bin/smu && make) || die "Cannot build smu"

nav="<li><a href='/'>home</a></li>"

for file in *.md; do
    filename=${file%.md}

    if [ "$filename" != "readme" ]; then
        nav="$nav<li><a href='/$filename.html'>$filename</a></li>"
    fi
done

rm -rf public
mkdir public || die "Cannot create public"

for file in *.md; do
    filename=${file%.md}
    pagetitle="PurrLinux"
    page=$(sed -n '/^# /{s/^# //; p; q;}' "$file")

    if [ "$filename" != "readme" ]; then
        pagetitle="$pagetitle | $filename"
    fi

    if [ "$filename" = "readme" ];then 
        filename="index" 
    fi

    content=$(awk '
    !found && /^# / {
        found=1
        next
    }
    { print }
    ' "$file" | bin/smu/smu) || die "Cannot convert $file"
    styles=$(cat web/style.css)

    awk \
        -v styles="$styles" \
        -v pagetitle="$pagetitle" \
        -v page="$page" \
        -v nav="$nav" \
        -v content="$content" '
    {
        gsub(/%%STYLES%%/, styles)
        gsub(/%%PAGETITLE%%/, pagetitle)
        gsub(/%%PAGE%%/, page)
        gsub(/%%NAV%%/, nav)
        gsub(/%%CONTENT%%/, content)
        print
    }
    ' web/stub.html > "public/$filename.html"
done