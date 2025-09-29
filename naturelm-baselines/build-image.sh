#!/bin/bash

case $1 in 
  hsn|uhh|sne|ssw|per|nes)
    ;;
  *)
    echo "USAGE: build-image.sh {REGION}"
    echo "Region must be hsn, uhh, sne, ssw, per, or nes"
    exit 1
    ;;
esac

REGION_LOWER=$1
REGION_UPPER=$(echo "$1" | tr '[:lower:]' '[:upper:]')

mkdir "/tmp/naturelm-${REGION_LOWER}-image"
cd "/tmp/naturelm-${REGION_LOWER}-image"

cat <<'EOF' > entrypoint.sh
#!/bin/bash
set -e

HSN_SPECIES="American Pipit, American Robin, Brewer's Blackbird, \
Cassin's Finch, Clark's Nutcracker, Dark-eyed Junco, Dusky Flycatcher, \
Fox Sparrow, Gray-crowned Rosy-Finch, Hermit Thrush, Mallard, \
Mountain Bluebird, Mountain Chickadee, Northern Flicker, \
Orange-crowned Warbler, Rock Wren, Spotted Sandpiper, Warbling Vireo, \
White-crowned Sparrow, Yellow Warbler, Yellow-rumped Warbler"

UHH_SPECIES="Hawaii Akepa, Apapane, Band-rumped Storm-Petrel, Black Francolin, \
California Quail, Chukar, Common Waxbill, Hawaii Elepaio, Erckel's Francolin, \
Hawaii Amakihi, Hawaii Creeper, Hawaiian Goose, Hawaiian Hawk, \
Hawaiian Petrel, House Finch, Iiwi, Japanese Bush Warbler, Kalij Pheasant, \
Chinese Hwamei, Northern Cardinal, Omao, Palila, Red-billed Leiothrix, \
Eurasian Skylark, Warbling White-eye, Wild Turkey, Yellow-fronted Canary"

SNE_SPECIES="Acorn Woodpecker, American Goldfinch, American Robin, \
Anna's Hummingbird, Band-tailed Pigeon, Bewick's Wren, Black-headed Grosbeak, \
Brown-headed Cowbird, Brown Creeper, Black-throated Gray Warbler, \
Canada Goose, Cassin's Finch, Cassin's Vireo, Chestnut-backed Chickadee, \
Common Raven, Dark-eyed Junco, Dusky Flycatcher, Evening Grosbeak, \
Fox Sparrow, Green-tailed Towhee, Golden-crowned Kinglet, \
Hammond's Flycatcher, Hermit Thrush, Hermit Warbler, House Wren, \
Hutton's Vireo, Lazuli Bunting, Lincoln's Sparrow, MacGillivray's Warbler, \
Mountain Chickadee, Mourning Dove, Mountain Quail, Nashville Warbler, \
Northern Flicker, Olive-sided Flycatcher, Orange-crowned Warbler, \
Pacific-slope Flycatcher, Pine Siskin, Purple Finch, Red-breasted Nuthatch, \
Red Crossbill, Ruby-crowned Kinglet, Spotted Towhee, Steller's Jay, \
Swainson's Thrush, Townsend's Solitaire, Townsend's Warbler, Vesper Sparrow, \
Warbling Vireo, Western Tanager, Western Wood-Pewee, White-crowned Sparrow, \
White-headed Woodpecker, Williamson's Sapsucker, Wilson's Warbler, \
Yellow-rumped Warbler"

SSW_SPECIES="Alder Flycatcher, American Crow, American Goldfinch, \
American Redstart, American Robin, American Woodcock, Baltimore Oriole, \
Black-crowned Night-Heron, Belted Kingfisher, Blackburnian Warbler, \
Black-capped Chickadee, Blue Jay, Brown-headed Cowbird, Bobolink, Barred Owl, \
Brown Creeper, Black-throated Green Warbler, Blue-headed Vireo, \
Blue-winged Warbler, Canada Goose, Cedar Waxwing, Chestnut-sided Warbler, \
Common Grackle, Common Raven, Common Yellowthroat, Cooper's Hawk, \
Dark-eyed Junco, Downy Woodpecker, Eastern Bluebird, Eastern Kingbird, \
Eastern Phoebe, Eastern Towhee, Eastern Wood-Pewee, European Starling, \
Golden-crowned Kinglet, Great Blue Heron, Great Crested Flycatcher, \
Gray Catbird, Hairy Woodpecker, Hermit Thrush, Hooded Warbler, House Finch, \
House Wren, Killdeer, Mallard, Mourning Dove, Nashville Warbler, \
Northern Cardinal, Northern Flicker, Northern Waterthrush, Ovenbird, \
Pileated Woodpecker, Pine Siskin, Purple Finch, Red-breasted Nuthatch, \
Red-bellied Woodpecker, Red Crossbill, Red-eyed Vireo, Red-winged Blackbird, \
Ring-billed Gull, Rose-breasted Grosbeak, Ruby-crowned Kinglet, \
Rusty Blackbird, Scarlet Tanager, Snow Goose, Solitary Sandpiper, \
Song Sparrow, Swamp Sparrow, Tree Swallow, Tufted Titmouse, Tundra Swan, \
Veery, Warbling Vireo, White-breasted Nuthatch, White-throated Sparrow, \
Wood Duck, Wood Thrush, Yellow-bellied Sapsucker, Yellow Warbler, \
Yellow-rumped Warbler, Yellow-throated Vireo"

PER_SPECIES="Amazonian Barred-Woodcreeper, Amazonian Pygmy-Owl, \
Ash-throated Gnateater, Barred Forest-Falcon, Barred Antshrike, \
Bartlett's Tinamou, Band-tailed Manakin, Black Caracara, Black-billed Thrush, \
Black-capped Becard, Blue-crowned Trogon, Black-faced Antthrush, \
Black-faced Cotinga, Bluish-fronted Jacamar, Black-fronted Nunbird, \
Blue Ground Dove, Blue-headed Parrot, Black-throated Antbird, \
Black-tailed Trogon, Boat-billed Flycatcher, Bright-rumped Attila, \
Black-spotted Bare-eye, Buff-throated Foliage-gleaner, Amazonian Grosbeak, \
Buff-breasted Wren, Amazonian Motmot, Buckley's Forest-Falcon, \
Buff-throated Saltator, Buff-throated Woodcreeper, \
Chestnut-winged Foliage-gleaner, Cinereous Mourner, Cinereous Tinamou, \
Cinnamon-throated Woodcreeper, Collared Forest-Falcon, Collared Trogon, \
Common Potoo, Cobalt-winged Parakeet, Cinnamon-rumped Foliage-gleaner, \
Dull-capped Attila, Dusky-capped Flycatcher, Dusky-capped Greenlet, \
Dusky-headed Parakeet, Dusky-throated Antshrike, Elegant Woodcreeper, \
Euler's Flycatcher, Fasciated Antshrike, Ferruginous Pygmy-Owl, \
Forest Elaenia, Green-and-rufous Kingfisher, Gilded Barbet, \
Green-backed Trogon, Golden-crowned Spadebill, Goeldi's Antbird, \
Golden-green Woodpecker, Grayish Mourner, Blue-gray Saltator, \
Gray-capped Flycatcher, Great Antshrike, Green Ibis, Great Tinamou, \
Gray-fronted Dove, Gray Antwren, Gray Antbird, Gray-crowned Flycatcher, \
Gray-cowled Wood-Rail, Hauxwell's Thrush, Horned Screamer, \
Lemon-throated Barbet, Little Tinamou, Little Woodpecker, \
Long-billed Woodcreeper, Long-winged Antwren, Mealy Parrot, Musician Wren, \
Olive Oropendola, Olivaceous Woodcreepe, Paradise Tanager, Pale-vented Pigeon, \
Piratic Flycatcher, Plain-brown Woodcreeper, Plain-throated Antwren, \
Plumbeous Antbird, Plumbeous Pigeon, Plain-winged Antshrike, \
Purple-throated Euphonia, Purple-throated Fruitcrow, Pygmy Antwren, \
Red-crowned Ant-Tanager, Red-bellied Macaw, Red-necked Woodpecker, \
Ringed Antpipit, Ringed Kingfisher, Ringed Woodpecker, Royal Flycatcher, \
Russet-backed Oropendola, Rufous-capped Antthrush, Ruddy Pigeon, \
Rufous-fronted Antthrush, Rusty-fronted Tody-Flycatcher, Ruddy Quail-Dove, \
Scaled Pigeon, Scale-breasted Woodpecker, Screaming Piha, \
Solitary Black Cacique, Speckled Chachalaca, Spix's Guan, \
Spot-winged Antshrike, Squirrel Cuckoo, Straight-billed Woodcreeper, \
Striped Cuckoo, Striped Woodcreeper, Streaked Xenops, Starred Wood-Quail, \
Tawny-bellied Screech-Owl, Thrush-like Wren, Undulated Tinamou, \
Amazonian Trogon, Western Striolated-Puffbird, White-bellied Tody-Tyrant, \
White-crested Spadebill, White-flanked Antwren, White-lored Tyrannulet, \
White-necked Thrush, White-rumped Sirystes, White-throated Toucan, \
White-throated Woodpecker, White-winged Becard, Wing-barred Piprites, \
Yellow-crowned Tyrannulet, Yellow-margined Flycatcher, Yellow-rumped Cacique, \
Yellow-tufted Woodpecker"

NES_SPECIES="Acorn Woodpecker, Andean Emerald, Andean Solitaire, \
Azara's Spinetail, Bananaquit, Black-chested Jay, Black-capped Tanager, \
Black-headed Saltator, Boat-billed Flycatcher, Brown Jay, \
Bronze-winged Parrot, Lesson's Motmot, Blue-gray Tanager, \
Buff-throated Saltator, Blue-vented Hummingbird, Chestnut-capped Brushfinch, \
Clay-colored Thrush, Colombian Chachalaca, Common Pauraque, Common Potoo, \
Common Tody-Flycatcher, Crimson-fronted Parakeet, Dusky-capped Flycatcher, \
Flame-rumped Tanager, Golden-faced Tyrannulet, Great Kiskadee, \
Gray-headed Chachalaca, Green Jay, Great-tailed Grackle, Gray Hawk, \
Gray-cowled Wood-Rail, Andean Motmot, Hoffmann's Woodpecker, House Wren, \
Keel-billed Toucan, Laughing Falcon, Lineated Woodpecker, Little Tinamou, \
Long-tailed Manakin, Masked Tityra, Melodious Blackbird, Melodious Warbler, \
Montezuma Oropendola, Orange-billed Nightingale-Thrush, \
Olivaceous Woodcreeper, Orange-chinned Parakeet, Orange-fronted Parakeet, \
Cabanis's Wren, Cabanis's Ground-Sparrow, Rufous-and-white Wren, \
Red-crowned Ant-Tanager, Red-billed Pigeon, Red-headed Barbet, \
Ringed Kingfisher, Roadside Hawk, Rose-throated Becard, \
Rufous-tailed Hummingbird, Russet-backed Oropendola, Rufous-breasted Wren, \
Rufous-collared Sparrow, Rufous-capped Warbler, Russet-crowned Warbler, \
Rusty-margined Flycatcher, Rufous-naped Wren, Scrub Tanager, \
Silver-beaked Tanager, Slate-throated Redstart, Social Flycatcher, \
Squirrel Cuckoo, Streak-headed Woodcreeper, Streaked Saltator, \
Steely-vented Hummingbird, Tennessee Warbler, Tropical Kingbird, \
Tropical Screech-Owl, White-eared Ground-Sparrow, Western Wood-Pewee, \
White-crowned Parrot, White-fronted Parrot, Whiskered Wren, \
White-tipped Dove, Yellow-bellied Elaenia, Yellow-backed Oriole, \
Yellow-crowned Euphonia, Yellow-faced Grassquit, Yellow-headed Caracara, \
Yellow Warbler, Yellow-throated Euphonia, Yellow-throated Vireo"

SPECIES=""

case $REGION_LOWER in
  hsn) SPECIES=$HSN_SPECIES ;;
  uhh) SPECIES=$UHH_SPECIES ;;
  sne) SPECIES=$SNE_SPECIES ;;
  ssw) SPECIES=$SSW_SPECIES ;;
  per) SPECIES=$PER_SPECIES ;;
  nes) SPECIES=$NES_SPECIES ;;
  *) echo "Error assigning region species" ; exit 1 ;;
esac

PROMPT="You are an expert in bird sound recognition and classification. These \
audio recordings are bird calls collected in the wild and they belong to one \
of the following categories: [$SPECIES]. Please analyze the audio of these \
birds and determine which kind of bird it is. If there are no bird calls in \
the audio, output \"None\". Please directly output your answer and do not \
output any irrelevant text. An example of output: \"wren, parrot\"."

pip install uv
uv sync

pip install --upgrade huggingface_hub
huggingface-cli login --token [huggingface-token]

curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
./aws/install

aws s3 cp --recursive "s3://danielbonkowsky-birdtrainer/${REGION_UPPER}/soundscape_data/" birdset-assets

uv run naturelm infer \
  --cfg-path configs/inference.yml \
  --audio-path birdset-assets \
  --query "$PROMPT" \
  --window-length-seconds 10.0 \
  --hop-length-seconds 10.0

aws s3 mv inference_output.jsonl "s3://danielbonkowsky-birdtrainer/${REGION_UPPER}/naturelm-output-multilabel.jsonl"
EOF

cat <<EOF > Dockerfile
FROM python:3.13-bookworm

RUN apt-get update && git clone https://github.com/earthspecies/NatureLM-audio.git

WORKDIR NatureLM-audio

COPY entrypoint.sh .
RUN chmod +x entrypoint.sh

ENV REGION_LOWER=$REGION_LOWER
ENV REGION_UPPER=$REGION_UPPER

CMD ["./entrypoint.sh"]
EOF

docker buildx build \
-t "gitlab-registry.nrp-nautilus.io/danielbonkowsky/naturelm-audio/${REGION_LOWER}:latest" \
--platform linux/amd64,linux/arm64 .

docker push "gitlab-registry.nrp-nautilus.io/danielbonkowsky/naturelm-audio/${REGION_LOWER}:latest"

cd /tmp
rm -rf "/tmp/naturelm-${REGION_LOWER}-image"