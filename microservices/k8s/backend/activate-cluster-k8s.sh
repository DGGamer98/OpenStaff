#Settaggio ambiente
minikube start -p example-openstaff --driver=docker --nodes=3
minikube profile list
minikube start -p example-openstaff
kubectl apply -f namespace.yml
kubectl config set-context --current --namespace=openstaff
minikube profile list

kubectl label nodes example-openstaff-m02 node-type=backend
kubectl label nodes example-openstaff-m03 node-type=backend

#apply dei manifest
kubectl apply -f deployment.yml
kubectl apply -f configMap.yml
kubectl apply -f service.yml
kubectl apply -f monitoring-cluster.yml

#controllo oggetti kubernetes se sono attivi
kubectl get deployment
kubectl get configMap
kubectl get service
