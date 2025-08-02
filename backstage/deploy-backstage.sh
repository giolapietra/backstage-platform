#!/bin/bash
# Backstage Production Deployment Script
# Based on official Backstage Kubernetes deployment guide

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

# Function to check if deployment was successful
check_deployment_status() {
    local namespace=$1
    local deployment=$2
    local timeout=${3:-300}
    
    print_info "Waiting for deployment $deployment to be ready (timeout: ${timeout}s)..."
    
    if kubectl wait --for=condition=available --timeout=${timeout}s deployment/$deployment -n $namespace; then
        print_status "Deployment $deployment is ready"
        return 0
    else
        print_error "Deployment $deployment failed to become ready within ${timeout}s"
        return 1
    fi
}

# Function to check if pods are running
check_pods_status() {
    local namespace=$1
    local timeout=${2:-300}
    
    print_info "Checking pod status in namespace $namespace..."
    
    local end_time=$((SECONDS + timeout))
    while [ $SECONDS -lt $end_time ]; do
        local pending_pods=$(kubectl get pods -n $namespace --no-headers | grep -v Running | grep -v Completed | wc -l)
        if [ $pending_pods -eq 0 ]; then
            print_status "All pods are running in namespace $namespace"
            kubectl get pods -n $namespace
            return 0
        fi
        
        print_info "Waiting for $pending_pods pods to be ready..."
        sleep 10
    done
    
    print_error "Some pods did not start within ${timeout}s"
    kubectl get pods -n $namespace
    return 1
}

# Main deployment function
deploy_backstage() {
    print_header "Backstage Production Deployment"
    
    # Check if we're in the right directory
    if [[ ! -f "kustomization.yaml" ]]; then
        print_error "Not in backstage directory. Please run from /data/workspace/platforms/rdp/apps/core/backstage/"
        exit 1
    fi
    
    # Verify cluster connectivity
    print_header "1. Cluster Connectivity Check"
    if ! kubectl cluster-info &>/dev/null; then
        print_error "Cannot connect to Kubernetes cluster"
        exit 1
    fi
    print_status "Kubernetes cluster is accessible"
    
    # Deploy using kustomize
    print_header "2. Deploying Backstage Components"
    print_info "Applying Kubernetes manifests via kustomize..."
    
    if kubectl apply -k . --timeout=60s; then
        print_status "Kubernetes manifests applied successfully"
    else
        print_error "Failed to apply Kubernetes manifests"
        exit 1
    fi
    
    # Wait for namespace to be ready
    print_header "3. Namespace Verification"
    if kubectl get namespace backstage &>/dev/null; then
        print_status "Backstage namespace is ready"
    else
        print_error "Backstage namespace was not created"
        exit 1
    fi
    
    # Check PostgreSQL deployment
    print_header "4. PostgreSQL Database Deployment"
    if check_deployment_status "backstage" "postgres" 180; then
        print_status "PostgreSQL is deployed successfully"
        
        # Wait a bit more for PostgreSQL to be fully ready
        print_info "Waiting for PostgreSQL to be fully ready..."
        sleep 30
        
        # Test database connectivity
        print_info "Testing PostgreSQL connectivity..."
        if kubectl exec -n backstage deployment/postgres -- psql -U postgres -d backstage -c "SELECT 1;" &>/dev/null; then
            print_status "PostgreSQL is accessible and ready"
        else
            print_warning "PostgreSQL is running but may not be fully initialized yet"
        fi
    else
        print_error "PostgreSQL deployment failed"
        kubectl logs -n backstage deployment/postgres --tail=50
        exit 1
    fi
    
    # Check Backstage application deployment
    print_header "5. Backstage Application Deployment"
    if check_deployment_status "backstage" "backstage" 300; then
        print_status "Backstage application is deployed successfully"
    else
        print_error "Backstage application deployment failed"
        kubectl logs -n backstage deployment/backstage --tail=50
        exit 1
    fi
    
    # Final status check
    print_header "6. Final Deployment Status"
    if check_pods_status "backstage" 60; then
        print_status "All Backstage components are running successfully"
    else
        print_warning "Some components may still be starting up"
    fi
    
    # Display service information
    print_header "7. Service Information"
    print_info "Services in backstage namespace:"
    kubectl get svc -n backstage
    
    print_info "Ingress configuration:"
    kubectl get ingress -n backstage
    
    # Health check
    print_header "8. Health Check"
    print_info "Attempting to check Backstage health endpoint..."
    
    # Get the service endpoint
    local backstage_service=$(kubectl get svc -n backstage backstage-service -o jsonpath='{.spec.clusterIP}')
    if [[ -n "$backstage_service" ]]; then
        print_info "Backstage service is available at: $backstage_service:7007"
        
        # Try health check (may fail initially as app starts up)
        if kubectl run curl-test --image=curlimages/curl --rm -i --restart=Never -- curl -s http://$backstage_service:7007/healthcheck; then
            print_status "Backstage health check passed"
        else
            print_warning "Health check failed - application may still be starting up"
        fi
    fi
    
    print_header "🎉 Deployment Complete!"
    print_status "Backstage has been deployed successfully to the 'backstage' namespace"
    print_info "Access URL: http://backstage.rdp.local (once ingress is configured)"
    print_info "Internal URL: http://$backstage_service:7007"
    
    print_header "Next Steps"
    echo "1. Configure your GitHub OAuth application"
    echo "2. Update backstage-secrets with real GitHub credentials"
    echo "3. Restart the backstage deployment: kubectl rollout restart deployment/backstage -n backstage"
    echo "4. Access the Backstage UI via the configured ingress"
    
    print_header "Monitoring Commands"
    echo "• Check pods: kubectl get pods -n backstage"
    echo "• Check logs: kubectl logs -n backstage deployment/backstage -f"
    echo "• Check services: kubectl get svc -n backstage"
    echo "• Port forward for testing: kubectl port-forward -n backstage svc/backstage-service 7007:7007"
}

# Function to handle cleanup on failure
cleanup_on_failure() {
    print_error "Deployment failed. Checking for partial deployment..."
    
    if kubectl get namespace backstage &>/dev/null; then
        print_info "Backstage namespace exists. You may want to clean up:"
        echo "kubectl delete namespace backstage"
    fi
}

# Trap to handle failures
trap cleanup_on_failure ERR

# Run deployment
deploy_backstage

print_status "Deployment script completed successfully!"
