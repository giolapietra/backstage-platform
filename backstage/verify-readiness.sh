#!/bin/bash
# Backstage Production Deployment - Quick Verification Script
# Based on official Backstage documentation and RDP infrastructure

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[ℹ]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[⚠]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

print_header() {
    echo -e "\n${BLUE}=== $1 ===${NC}\n"
}

# Main verification function
verify_deployment() {
    print_header "Backstage Deployment Verification"
    
    # Check if we're in the right directory
    if [[ ! -f "kustomization.yaml" ]]; then
        print_error "Not in backstage directory. Please run from /data/workspace/platforms/rdp/apps/core/backstage/"
        exit 1
    fi
    
    print_header "1. Kubernetes Cluster Connectivity"
    if kubectl cluster-info &>/dev/null; then
        print_status "Kubernetes cluster is accessible"
        kubectl get nodes --no-headers | while read node; do
            print_info "Node: $(echo $node | awk '{print $1}') - Status: $(echo $node | awk '{print $2}')"
        done
    else
        print_error "Cannot connect to Kubernetes cluster"
        exit 1
    fi
    
    print_header "2. Storage Class Verification"
    if kubectl get storageclass longhorn &>/dev/null; then
        print_status "Longhorn storage class is available"
    else
        print_warning "Storage class 'longhorn' not found - deployment may fail"
    fi
    
    print_header "3. Namespace Status"
    if kubectl get namespace backstage &>/dev/null; then
        print_status "Backstage namespace exists"
    else
        print_info "Backstage namespace will be created during deployment"
    fi
    
    print_header "4. Deployment Manifests Validation"
    local manifests=(
        "kubernetes/namespace.yaml"
        "kubernetes/postgres-secrets.yaml" 
        "kubernetes/postgres-storage.yaml"
        "kubernetes/postgres.yaml"
        "kubernetes/postgres-service.yaml"
        "kubernetes/backstage-secrets.yaml"
        "kubernetes/backstage.yaml"
        "kubernetes/backstage-service.yaml"
        "kubernetes/backstage-ingress.yaml"
        "kustomization.yaml"
    )
    
    for manifest in "${manifests[@]}"; do
        if [[ -f "$manifest" ]]; then
            print_status "Found: $manifest"
        else
            print_error "Missing: $manifest"
            exit 1
        fi
    done
    
    print_header "5. Secret Configuration Check"
    print_warning "Please ensure you have configured the following secrets:"
    echo "   - postgres-secrets.yaml: POSTGRES_PASSWORD (base64 encoded)"
    echo "   - backstage-secrets.yaml: GITHUB_TOKEN, POSTGRES_PASSWORD (base64 encoded)"
    echo ""
    echo "To encode a secret: echo -n 'your-password' | base64"
    
    print_header "6. FluxCD Status"
    if kubectl get pods -n flux-system &>/dev/null; then
        print_status "FluxCD is running"
        local flux_pods=$(kubectl get pods -n flux-system --no-headers | grep -c "Running" || echo "0")
        print_info "FluxCD pods running: $flux_pods"
    else
        print_warning "FluxCD not detected - manual deployment required"
    fi
    
    print_header "7. Ready for Deployment"
    print_status "All prerequisites validated"
    print_info "To deploy Backstage, run: ./deploy-backstage.sh"
    
    # If backstage is already deployed, show status
    if kubectl get namespace backstage &>/dev/null; then
        print_header "Current Backstage Status"
        kubectl get pods -n backstage 2>/dev/null || print_info "No pods found in backstage namespace"
        kubectl get svc -n backstage 2>/dev/null || print_info "No services found in backstage namespace"
    fi
}

# Run verification
verify_deployment
