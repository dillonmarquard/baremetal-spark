# Keycloak
kubectl apply -f kubernetes/keycloak/keycloak.yaml

# Keycloak Ingress (keycloak-web.localhost)
kubectl apply -f kubernetes/keycloak/keycloak-ingress.yaml

# k3d cluster delete example