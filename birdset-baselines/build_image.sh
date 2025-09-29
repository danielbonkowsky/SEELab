#!/bin/bash

case $1 in
  mt|lt)
    ;;
  *)
    echo "USAGE: run_experiment.sh {SIZE} {REGION} {MODEL}"
    echo "Dataset size must be mt or lt"
    exit 1
    ;;
esac

case $2 in 
  hsn|uhh|nbp|sne|ssw|per|nes)
    ;;
  *)
    echo "USAGE: run_experiment.sh {SIZE} {REGION} {MODEL}"
    echo "Region must be hsn, uhh, nbp, sne, ssw, per, or nes"
    exit 1
    ;;
esac

case $3 in
  ast|convnext|eat|efficientnet|wav2vec2)
    ;;
  *)
    echo "USAGE: run_experiment.sh {SIZE} {REGION} {MODEL}"
    echo "Model must be ast, convnext, eat, efficientnet, or wav2vec2"
    exit 1
    ;;
esac

SIZE_LOWER=$1
SIZE_UPPER=$(echo "$1" | tr '[:lower:]' '[:upper:]')

REGION_LOWER=$2
REGION_UPPER=$(echo "$2" | tr '[:lower:]' '[:upper:]')

MODEL_LOWER=$3
MODEL_UPPER=$(echo "$3" | tr '[:lower:]' '[:upper:]')

mkdir "/tmp/${SIZE_UPPER}-${REGION_UPPER}-${MODEL_UPPER}-image"
cd "/tmp/${SIZE_UPPER}-${REGION_UPPER}-${MODEL_UPPER}-image"

echo "\
#!/bin/bash
pip install -e .
huggingface-cli login --token [login-token]

if [ ! -d \"data_birdset/background_noise\" ]; then
    echo \"Downloading background noise...\"
    python resources/utils/download_background_noise.py
fi

exec python birdset/eval.py experiment=\"birdset_neurips24/${REGION_UPPER}/${SIZE_UPPER}/${MODEL_LOWER}.yaml\"\
" > entrypoint.sh

echo "\
FROM python:3.10-bookworm

RUN apt-get update && git clone https://github.com/danielbonkowsky/BirdSet.git

WORKDIR BirdSet

COPY entrypoint.sh .
RUN chmod +x entrypoint.sh

CMD [\"./entrypoint.sh\"]\
" > Dockerfile

docker buildx build \
-t "gitlab-registry.nrp-nautilus.io/danielbonkowsky/birdset-baselines/${SIZE_LOWER}-${REGION_LOWER}-${MODEL_LOWER}:latest" \
--platform linux/amd64,linux/arm64 .

docker push gitlab-registry.nrp-nautilus.io/danielbonkowsky/birdset-baselines/${SIZE_LOWER}-${REGION_LOWER}-${MODEL_LOWER}:latest

# TODO: Remove image with 'docker rmi`

cd /tmp
rm -rf "${SIZE_UPPER}-${REGION_UPPER}-${MODEL_UPPER}-image"
