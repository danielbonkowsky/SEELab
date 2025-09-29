#!/bin/bash

case $1 in 
  hsn|uhh|sne|ssw|per|nes)
    ;;
  *)
    echo "USAGE: run-experiment.sh {REGION}"
    echo "Region must be hsn, uhh, sne, ssw, per, or nes"
    exit 1
    ;;
esac

echo "\
apiVersion: batch/v1
kind: Job
metadata:
  name: naturelm-$1-job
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
      - name: naturelm-$1-job
        image: gitlab-registry.nrp-nautilus.io/danielbonkowsky/naturelm-audio/$1:latest
        env:
        - name: PYTORCH_CUDA_ALLOC_CONF
          value: \"expandable_segments:True\"
        - name: HYDRA_FULL_ERROR
          value: \"1\"
        - name: AWS_ACCESS_KEY_ID
          value: \"AWS_KEY\"
        - name: AWS_SECRET_ACCESS_KEY
          value: \"AWS_SECRET_KEY\"
        - name: AWS_REGION
          value: \"us-west-1\"
        volumeMounts:
        - mountPath: /dev/shm
          name: dshm
        resources:
           limits:
             memory: 64Gi
             cpu: 5
             nvidia.com/gpu: 3
           requests:
             memory: 64Gi
             cpu: 5
             nvidia.com/gpu: 3
      volumes:
      - name: dshm
        emptyDir:
          medium: Memory
          sizeLimit: \"16Gi\"
      restartPolicy: Never
  backoffLimit: 1\
" | kubectl create -f -