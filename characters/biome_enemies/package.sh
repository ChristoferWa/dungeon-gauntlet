#!/usr/bin/env bash
set -e
work=$(mktemp -d)
export MAGICK_THREAD_LIMIT=2
cd characters/biome_enemies/review
font=../../../ui/cartoon/art/LilitaOne-Regular.ttf
titles=('Hollow Caverns' 'Forgotten Crypt' 'The Molten Forge' 'Frostbound Citadel' 'The Abyss')
names=('Bonecrawler' 'Flesh Hound' 'Grave Hexer' 'Venom Spider' 'Broodmother' 'Crypt Guard' 'Grave Hexer' 'Restless Specter' 'Skeletal Reaper' 'Bone King' 'Flame Imp' 'Molten Golem' 'Forge Guardian' 'Fire Elemental' 'The Infernal Smith' 'Frost Wolf' 'Frozen Guard' 'Ice Elemental' 'Frost Mage' 'The Frozen Warlord' 'Void Stalker' 'Corrupted Knight' 'Abyssal Caster' 'Shadow Beast' 'The Abyssal King')
colors=(b2e959 64e7cd ff984f 79d9ff df88ff)
for i in {0..4}; do
test -f act${i}_63.png
for j in {0..4}; do
x=$((j%2*240)); y=$((j/2*215)); if [ "$j" = 4 ];then x=120; y=470; fi
height=228; if [ "$j" = 4 ];then height=263;fi
convert lineup$i.png -crop 240x${height}+$x+$y +repage -background '#221f39' -alpha remove -gravity south -extent 240x263 -splice 0x32 -font "$font" -pointsize 21 -fill white -annotate +0+9 "${names[i*5+j]}" "$work"/t$j.png
done
convert "$work"/t[0-4].png +append -gravity north -background '#17152b' -splice 0x46 -gravity northwest -fill "#${colors[i]}" -font "$font" -pointsize 26 -annotate +22+7 "0$((i+1))    ${titles[i]}" "$work"/row$i.png
cp act${i}_16.png combat$i.png
ffmpeg -loglevel error -y -framerate 12 -i act${i}_%02d.png -filter_complex 'scale=300:500:flags=lanczos,split[a][b];[a]palettegen[p];[b][p]paletteuse=dither=bayer:bayer_scale=3' -loop 0 motion$i.gif
done
convert "$work"/row[0-4].png -append -quality 94 collection.jpg
