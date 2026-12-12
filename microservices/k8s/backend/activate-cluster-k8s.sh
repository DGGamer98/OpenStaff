#!/usr/bin/env bash
# Avvio ambiente OpenStaff su minikube (idempotente).
# Uso:  ./openstaff-setup.sh          -> applica solo cio' che non esiste ancora
#       ./openstaff-setup.sh --force  -> riapplica tutti i manifest (utile dopo aver modificato gli yaml)

set -uo pipefail
cd "$(dirname "$0")" || exit 1

# ---------- Configurazione ----------
PROFILE="example-openstaff"
NAMESPACE="openstaff"
NODES=3
LABEL_KEY="node-type"
LABEL_VALUE="backend"
BACKEND_NODES=("example-openstaff-m02" "example-openstaff-m03")

NAMESPACE_FILE="namespace.yml"
MANIFESTS=("configMap.yml" "deployment.yml" "service.yml" "monitoring-cluster.yml")

FORCE=false
[[ "${1:-}" == "--force" ]] && FORCE=true

# ---------- Log ----------
log()  { echo "[$(date +%H:%M:%S)] [INFO]  $*"; }
skip() { echo "[$(date +%H:%M:%S)] [SKIP]  $*"; }
ok()   { echo "[$(date +%H:%M:%S)] [OK]    $*"; }
err()  { echo "[$(date +%H:%M:%S)] [ERROR] $*" >&2; }

ERRORS=0

# ---------- Cluster ----------
start_cluster() {
  if minikube status -p "$PROFILE" >/dev/null 2>&1; then
    skip "Il cluster '$PROFILE' e' gia' attivo."
  elif minikube profile list -o json 2>/dev/null | grep -q "\"Name\": *\"$PROFILE\""; then
    log "Il profilo '$PROFILE' esiste ma non e' attivo: lo avvio..."
    minikube start -p "$PROFILE" || { err "Avvio del cluster fallito."; exit 1; }
  else
    log "Creo il cluster '$PROFILE' con $NODES nodi..."
    minikube start -p "$PROFILE" --driver=docker --nodes="$NODES" || { err "Creazione del cluster fallita."; exit 1; }
  fi
  minikube profile list
}

# ---------- Label dei nodi ----------
label_nodes() {
  for node in "${BACKEND_NODES[@]}"; do
    if ! kubectl get node "$node" >/dev/null 2>&1; then
      err "Il nodo '$node' non esiste."
      ERRORS=$((ERRORS + 1))
      continue
    fi
    current=$(kubectl get node "$node" -o jsonpath="{.metadata.labels.${LABEL_KEY//./\\.}}")
    if [[ "$current" == "$LABEL_VALUE" ]]; then
      skip "Il nodo '$node' ha gia' ${LABEL_KEY}=${LABEL_VALUE}."
    else
      [[ -n "$current" ]] && log "Il nodo '$node' ha ${LABEL_KEY}=${current}: lo sovrascrivo."
      kubectl label node "$node" "${LABEL_KEY}=${LABEL_VALUE}" --overwrite \
        && ok "Label ${LABEL_KEY}=${LABEL_VALUE} applicata a '$node'."
    fi
  done
}

# ---------- Manifest ----------
apply_manifest() {
  local file="$1"
  if [[ ! -f "$file" ]]; then
    err "File '$file' non trovato."
    ERRORS=$((ERRORS + 1))
    return
  fi
  if [[ "$FORCE" == false ]] && kubectl get -f "$file" -o name >/dev/null 2>&1; then
    skip "'$file' e' gia' applicato (usa --force per riapplicarlo)."
  else
    log "Applico '$file'..."
    if kubectl apply -f "$file"; then
      ok "'$file' applicato."
    else
      err "Apply di '$file' fallito."
      ERRORS=$((ERRORS + 1))
    fi
  fi
}

# ---------- Esecuzione ----------
log "=== Settaggio ambiente ==="
start_cluster

apply_manifest "$NAMESPACE_FILE"
kubectl config set-context --current --namespace="$NAMESPACE" >/dev/null \
  && ok "Namespace di default del contesto: $NAMESPACE"

log "=== Label dei nodi ==="
label_nodes

log "=== Apply dei manifest ==="
for m in "${MANIFESTS[@]}"; do
  apply_manifest "$m"
done

log "=== Stato degli oggetti Kubernetes ==="
echo "--- Deployment ---"; kubectl get deployment
echo "--- ConfigMap ---";  kubectl get configmap
echo "--- Service ---";    kubectl get service
echo "--- Pod (con nodo) ---"; kubectl get pods -o wide

if (( ERRORS > 0 )); then
  err "Completato con $ERRORS errore/i."
  exit 1
fi
ok "Ambiente pronto."