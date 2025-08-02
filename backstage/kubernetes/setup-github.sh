#!/bin/bash

# Colores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 RDP Backstage GitHub Configuration Setup${NC}"
echo -e "${BLUE}===========================================${NC}"
echo

# Verificar que estamos en el directorio correcto
if [[ ! -f "backstage.yaml" ]]; then
    echo -e "${RED}❌ Error: Must run from kubernetes directory${NC}"
    exit 1
fi

echo -e "${YELLOW}📋 You need the following GitHub credentials:${NC}"
echo -e "${YELLOW}1. OAuth App Client ID${NC}"
echo -e "${YELLOW}2. OAuth App Client Secret${NC}"
echo -e "${YELLOW}3. Personal Access Token${NC}"
echo

# Solicitar credenciales
read -p "🔑 Enter GitHub OAuth Client ID: " GITHUB_CLIENT_ID
read -s -p "🔒 Enter GitHub OAuth Client Secret: " GITHUB_CLIENT_SECRET
echo
read -s -p "🔑 Enter GitHub Personal Access Token: " GITHUB_TOKEN
echo
echo

# Validar que se proporcionaron las credenciales
if [[ -z "$GITHUB_CLIENT_ID" || -z "$GITHUB_CLIENT_SECRET" || -z "$GITHUB_TOKEN" ]]; then
    echo -e "${RED}❌ Error: All credentials are required${NC}"
    exit 1
fi

echo -e "${BLUE}🔧 Creating GitHub secrets...${NC}"

# Crear el secret con las credenciales de GitHub
kubectl create secret generic backstage-github-secrets \
  --namespace=backstage \
  --from-literal=GITHUB_CLIENT_ID="$GITHUB_CLIENT_ID" \
  --from-literal=GITHUB_CLIENT_SECRET="$GITHUB_CLIENT_SECRET" \
  --from-literal=GITHUB_TOKEN="$GITHUB_TOKEN" \
  --dry-run=client -o yaml | kubectl apply -f -

if [[ $? -eq 0 ]]; then
    echo -e "${GREEN}✅ GitHub secrets created successfully${NC}"
else
    echo -e "${RED}❌ Error creating GitHub secrets${NC}"
    exit 1
fi

echo -e "${BLUE}🔧 Updating Backstage configuration...${NC}"

# Aplicar la configuración completa con GitHub
kubectl apply -f backstage-config-github.yaml

if [[ $? -eq 0 ]]; then
    echo -e "${GREEN}✅ GitHub configuration applied${NC}"
else
    echo -e "${RED}❌ Error applying GitHub configuration${NC}"
    exit 1
fi

echo -e "${BLUE}🔄 Restarting Backstage deployment...${NC}"

# Reiniciar el deployment para aplicar los cambios
kubectl rollout restart deployment/backstage -n backstage

echo -e "${BLUE}⏳ Waiting for deployment to be ready...${NC}"
kubectl rollout status deployment/backstage -n backstage --timeout=300s

if [[ $? -eq 0 ]]; then
    echo -e "${GREEN}✅ Backstage restarted successfully${NC}"
    echo
    echo -e "${GREEN}🎉 GitHub integration configured successfully!${NC}"
    echo -e "${YELLOW}📝 Next steps:${NC}"
    echo -e "${YELLOW}1. Port-forward: kubectl port-forward svc/backstage 8080:80 -n backstage${NC}"
    echo -e "${YELLOW}2. Open: http://localhost:8080${NC}"
    echo -e "${YELLOW}3. Click 'Sign In' and use GitHub OAuth${NC}"
else
    echo -e "${RED}❌ Error restarting Backstage${NC}"
    exit 1
fi
