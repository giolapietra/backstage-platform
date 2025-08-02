#!/bin/bash

# Script para configurar GitHub App secrets de forma segura
# NO commitear este script con valores reales

set -euo pipefail

echo "🔧 Configurando GitHub App Secrets para Backstage..."

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para codificar en base64
encode_base64() {
    echo -n "$1" | base64 -w 0
}

# Obtener valores existentes
echo -e "${BLUE}📋 Obteniendo valores existentes...${NC}"
POSTGRES_PASSWORD=$(kubectl get secret postgres-secrets -n backstage -o jsonpath='{.data.POSTGRES_PASSWORD}' 2>/dev/null || echo "")
AUTH_CLIENT_ID=$(kubectl get secret backstage-github-secrets -n backstage -o jsonpath='{.data.GITHUB_CLIENT_ID}' 2>/dev/null || echo "")
AUTH_CLIENT_SECRET=$(kubectl get secret backstage-github-secrets -n backstage -o jsonpath='{.data.GITHUB_CLIENT_SECRET}' 2>/dev/null || echo "")

# Solicitar valores de GitHub App
echo -e "${YELLOW}🔑 Introduce los valores de tu GitHub App:${NC}"
echo
read -p "App ID: " GITHUB_APP_ID
read -p "Client ID: " GITHUB_CLIENT_ID
read -p "Client Secret: " GITHUB_CLIENT_SECRET
read -p "Webhook Secret: " GITHUB_WEBHOOK_SECRET

echo -e "${YELLOW}📄 Pega tu Private Key (termina con línea vacía):${NC}"
GITHUB_PRIVATE_KEY=""
while IFS= read -r line; do
    [[ -z "$line" ]] && break
    GITHUB_PRIVATE_KEY+="$line"$'\n'
done

# Crear el secret
echo -e "${BLUE}🔐 Creando secret de GitHub App...${NC}"

kubectl create secret generic backstage-github-app-secrets \
    --namespace=backstage \
    --from-literal=GITHUB_APP_ID="$GITHUB_APP_ID" \
    --from-literal=GITHUB_CLIENT_ID="$GITHUB_CLIENT_ID" \
    --from-literal=GITHUB_CLIENT_SECRET="$GITHUB_CLIENT_SECRET" \
    --from-literal=GITHUB_WEBHOOK_SECRET="$GITHUB_WEBHOOK_SECRET" \
    --from-literal=GITHUB_PRIVATE_KEY="$GITHUB_PRIVATE_KEY" \
    --from-literal=AUTH_GITHUB_CLIENT_ID="$(echo "$AUTH_CLIENT_ID" | base64 -d)" \
    --from-literal=AUTH_GITHUB_CLIENT_SECRET="$(echo "$AUTH_CLIENT_SECRET" | base64 -d)" \
    --from-literal=POSTGRES_PASSWORD="$(echo "$POSTGRES_PASSWORD" | base64 -d)" \
    --dry-run=client -o yaml | kubectl apply -f -

# Etiquetar el secret
kubectl label secret backstage-github-app-secrets -n backstage \
    app.kubernetes.io/name=backstage \
    app.kubernetes.io/part-of=reevolutiva-platform \
    app.kubernetes.io/tier=core \
    --overwrite

echo -e "${GREEN}✅ GitHub App secret configurado exitosamente!${NC}"
echo -e "${YELLOW}📝 Próximos pasos:${NC}"
echo "1. Aplicar la nueva configuración: kubectl apply -f config/backstage-config-github-app.yaml"
echo "2. Actualizar el deployment para usar backstage-github-app-secrets"
echo "3. Verificar que la GitHub App esté instalada en la organización 'reevolutiva'"
