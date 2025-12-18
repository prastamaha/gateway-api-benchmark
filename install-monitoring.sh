#!/bin/bash

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts

cat <<EOF > prometheus-values.yaml
alertmanager:
  enabled: false
prometheus-node-exporter:
  enabled: false
prometheus-pushgateway:
  enabled: false
server:
  global:
    scrape_interval: 10s
    scrape_timeout: 5s
    evaluation_interval: 10s
  persistentVolume:
    enabled: true
EOF

helm upgrade --install prometheus prometheus-community/prometheus \
  -f prometheus-values.yaml \
  --namespace monitoring \
  --create-namespace


helm repo add grafana https://grafana.github.io/helm-charts

cat <<EOF > grafana-values.yaml
service:
  enabled: true
  type: LoadBalancer
datasources:
  datasources.yaml:
    apiVersion: 1
    datasources:
    - name: Prometheus
      type: prometheus
      url: http://prometheus-server.monitoring.svc.cluster.local
      access: proxy
      isDefault: true
EOF

helm upgrade --install grafana grafana/grafana -n monitoring --create-namespace -f grafana-values.yaml