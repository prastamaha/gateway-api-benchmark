#!/bin/bash

apt update && apt install -y fzf kubectx

cat <<'EOF' >> ~/.bashrc
# search kubernetes namespace with fzf
kns () {
        if [[ "$1" != "" ]]
        then
                kubens $1
        else
                NS=$(kubens | fzf)
                if [[ "$NS" == "" ]]
                then
                        return 0
                else
                        kubens $NS
                fi
        fi
}

# search kubernetes context with fzf
kx () {
        if [[ "$1" != "" ]]
        then
                kubectx $1
        else
                CONTEXT=$(kubectx | fzf)
                if [[ "$CONTEXT" == "" ]]
                then
                        return 0
                else
                        kubectx $CONTEXT
                fi
        fi
}

# kubernetes header info
kinfo() {
  echo ""
  echo "${BYellow}=========${Color_Off}"
  echo "time       : $(LANG=en_us_88591; date)"
  echo "cluster    : $(kubectl config current-context)"
  echo "namespace  : $(kubectl config view --minify -o jsonpath='{..namespace}')"
  echo "${BYellow}=========${Color_Off}"
  echo ""
}

# kubectl exec with fzf
kc() {
  if [[ "$@" == "" ]]; then
    echo "Usage:  kc COMMAND"
  else
    POD=$(kubectl get pods | sed -n '1d;p' | fzf | awk '{ print $1 }'); kubectl exec -it $POD -- $@;
  fi
}

# kubectl new context
knew() {
  NUM=$(echo $RANDOM)
  cp ~/.kube/config /tmp/config_$NUM
  KUBECONFIG=/tmp/config_$NUM
}

# kubernetes alias
alias k="kinfo && kubectl"
alias kg='k get'
alias kd='k describe'
alias ka='k apply'

EOF