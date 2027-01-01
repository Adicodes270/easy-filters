#!/bin/bash
# Checks folio-plugin in a throwaway home.
set -euo pipefail
here="$(dirname "$(readlink -f "$0")")"
id=$(jq -r .id "$here/manifest.json")
tmp=$(mktemp -d); trap 'rm -rf "${tmp:?}"' EXIT
export XDG_DATA_HOME="$tmp/data" XDG_CONFIG_HOME="$tmp/config"
dest="$XDG_DATA_HOME/folio/plugins/$id"; json="$XDG_CONFIG_HOME/omarchy/shell.json"
mkdir -p "$(dirname "$json")"
fail() { echo "FAIL: $1"; exit 1; }

"$here/folio-plugin" install; diff -r -x .installed-by-omarchy "$here/folio/$id" "$dest" || fail "install"
touch "$dest/stale"; "$here/folio-plugin" install; [[ ! -e $dest/stale ]] || fail "update"
echo "{\"plugins\":[{\"id\":\"$id\"}]}" > "$json"; "$here/folio-plugin" remove; [[ -d $dest ]] || fail "removed while enabled"
echo '{broken' > "$json"; "$here/folio-plugin" remove; [[ -d $dest ]] || fail "removed on unreadable settings"
echo '{"plugins":[]}' > "$json"; "$here/folio-plugin" remove; [[ ! -e $dest ]] || fail "kept after disable"
mkdir -p "$dest"; echo mine > "$dest/own"
! "$here/folio-plugin" install 2>/dev/null || fail "replaced someone else's folder"
"$here/folio-plugin" remove; [[ -f $dest/own ]] || fail "deleted someone else's folder"

# Reading Folio's settings, and the Z to A order.
PYTHONDONTWRITEBYTECODE=1 python3 - "$here" "$tmp" <<'PY'
import os, sys
from importlib.machinery import SourceFileLoader
from importlib.util import module_from_spec, spec_from_loader
here, tmp = sys.argv[1:]
def load(path):
    loader = SourceFileLoader("m", path)
    module = module_from_spec(spec_from_loader("m", loader))
    loader.exec_module(module)
    return module
f = load(f"{here}/filter")
i = load(f"{here}/folio/easy-filters/items")
f.CONF = f"{tmp}/folio.conf"
assert f.sorts() == {}
open(f.CONF, "w").write('[General]\nzoom=1\n\n[sorts]\n1\\path="/a/b, c"\n1\\sort=oldest\n2\\path=/\\x61\\xe9\n2\\sort=size\nsize=2\n\n[x]\ny=1\n')
saved = f.sorts()
assert saved == {"/a/b, c": "oldest", "/a\u00e9": "size"}, saved
assert f.order(saved, "/a/b, c/d") == "oldest" and f.order(saved, "/z") == "name"
d = f"{tmp}/list"; os.mkdir(d)
for n in ["img2", "img10", "Zoo", "\u00c9t\u00e9", "fox", "dog", ".hidden", "\u00b2"]: open(f"{d}/{n}", "w").close()
names = [x["name"] for x in i.items("reverse", d)]
assert names == ["Zoo", "img10", "img2", "fox", "\u00c9t\u00e9", "dog", "\u00b2"], names
os.mkdir(f"{d}/b2"); os.mkdir(f"{d}/b10")
assert [x["name"] for x in i.items("folders", d)] == ["b2", "b10"]
PY
echo "ok: $id"
