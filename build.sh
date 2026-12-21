#!/usr/bin/env sh

set -e

for i in "$@"; do
  case $i in
    -v=*|--version=*)
      VERSION="${i#*=}"
      shift
      ;;
    -*|--*)
      echo "usage: ./build.sh --version=1.0.0 or ./build.sh -v 1.0.0"
      exit 1
      ;;
    *)
      ;;
  esac
done

if [ "$VERSION" = '' ]; then
    echo "usage: ./build.sh --version=1.0.0 or ./build.sh -v 1.0.0"
    exit 1
fi

echo "VERSION = ${VERSION}"
export VERSION

# Prepare the structure
rm -rf output
mkdir -p output/META-INF

# Replace ${VERSION} in meta files
envsubst < pack.mcmeta > tmp
mv tmp output/pack.mcmeta

envsubst < fabric.mod.json > tmp
mv tmp output/fabric.mod.json

envsubst < META-INF/neoforge.mods.toml > tmp
mv tmp output/META-INF/neoforge.mods.toml

# Copy files
cp pack.png output/pack.png
cp LICENSE output/LICENSE
cp -r assets output/assets
cp -r data output/data

# Compress into the mod package, datapack and resourcepack
7z a -tzip example_pack_as_mod_"$VERSION".jar -w output/. # all in output folder
7z a -tzip example_pack_as_mod_"$VERSION"_datapack.zip -w output/. -xr!assets -xr!fabric.mod.json -xr!META-INF # only datapack related
7z a -tzip example_pack_as_mod_"$VERSION"_resourcepack.zip -w output/. -xr!data -xr!fabric.mod.json -xr!META-INF # only resourcepack related
