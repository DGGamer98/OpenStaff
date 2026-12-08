minikube profile list
minikube start -p example-openstaff
kubectl config set-context --current --namespace=openstaff
minikube profile list