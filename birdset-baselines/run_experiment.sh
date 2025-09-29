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

# Batch Job Features
#   * Requests 4 NVIDIA-A10 GPUs (24G of memory, necessary)
#   * Sets Wandb API key to download model (only EAT? also logging?)
#   * Sets Pytorch variable to avoid memory fragmentation
#   * Sets Hydra variable to get better error traces
#   * Requests 32G RAM, 55555 CPUs
#   * Attaches shared memory volume (see https://github.com/pytorch/pytorch/issues/2244) with 16G of memory

echo "\
apiVersion: batch/v1
kind: Job
metadata:
  name: daniel-$1-$2-$3-job
spec:
  template:
    spec:
      affinity:
        nodeAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            nodeSelectorTerms:
            - matchExpressions:
              - key: nvidia.com/gpu.product
                operator: In
                values:
                - NVIDIA-A10
      containers:
      - name: daniel-$1-$2-$3-job
        image: gitlab-registry.nrp-nautilus.io/danielbonkowsky/birdset-baselines/$1-$2-$3:latest
        env:
        - name: WANDB_API_KEY
          value: \"API_KEY\"
        - name: PYTORCH_CUDA_ALLOC_CONF
          value: \"expandable_segments:True\"
        - name: HYDRA_FULL_ERROR
          value: \"1\"
        volumeMounts:
        - mountPath: /dev/shm
          name: dshm
        resources:
           limits:
             memory: 64Gi
             cpu: 5
             nvidia.com/gpu: 4
           requests:
             memory: 64Gi
             cpu: 5
             nvidia.com/gpu: 4
      volumes:
      - name: dshm
        emptyDir:
          medium: Memory
          sizeLimit: \"16Gi\"
      restartPolicy: Never
  backoffLimit: 1\
" | kubectl create -f -
