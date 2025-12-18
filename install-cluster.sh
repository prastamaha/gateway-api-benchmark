#!/bin/bash

set -e

kind create cluster --config=kind-config.yaml --name research

helm repo add cilium https://helm.cilium.io/
helm install cilium cilium/cilium --version 1.18.5 \
   --namespace kube-system \
   --set image.pullPolicy=IfNotPresent \
   --set ipam.mode=kubernetes

cat <<EOF > /etc/sysctl.d/kind.conf
fs.inotify.max_user_instances=512
fs.inotify.max_user_watches=524288
EOF

sysctl --system

curl -LO "https://github.com/kubernetes-sigs/cloud-provider-kind/releases/download/v0.10.0/cloud-provider-kind_0.10.0_linux_amd64.tar.gz"
tar -xzf cloud-provider-kind_0.10.0_linux_amd64.tar.gz -C /usr/local/bin
rm cloud-provider-kind_0.10.0_linux_amd64.tar.gz


cat <<EOF | sudo tee /etc/systemd/system/cloud-provider-kind.service
[Unit]
Description=Cloud Provider for KIND
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/cloud-provider-kind
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable cloud-provider-kind
systemctl start cloud-provider-kind