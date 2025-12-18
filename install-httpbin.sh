#!/bin/bash

helm repo add matheusfm https://matheusfm.dev/charts
helm --namespace httpbin  install httpbin matheusfm/httpbin --create-namespace