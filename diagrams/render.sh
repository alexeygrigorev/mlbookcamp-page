#!/usr/bin/env bash
# Render every diagram source in this folder to its SVG in img/articles.
# Usage: DIAGRAM_CREATOR=~/git/diagram-creator ./diagrams/render.sh
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
out="$here/../img/articles"
tool="${DIAGRAM_CREATOR:-$HOME/git/diagram-creator}"
render() { uv run --quiet --project "$tool" diagram-creator "$here/$1.json" "$out/$2.svg"; }
mkdir -p "$out/k8s"
render k8s-cluster k8s/cluster
render k8s-gateway-tf-serving k8s/gateway-tf-serving
render eks-tools k8s/eks-tools
render aws-user aws/user
render aws-ec2-access aws/ec2-access
render kfserving-request kubeflow/request
render kfserving-transformer kubeflow/transformer
render python-slicing python/slicing
