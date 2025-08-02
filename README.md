# RDP Backstage Platform

This repository contains the complete Backstage Developer Platform implementation for Reevolutiva.

## 🚀 Quick Start

- **Production URL**: https://backstage.reevolutiva.cl
- **Repository**: https://github.com/reevolutiva/backstage-platform

## 📁 Structure

```
backstage/
├── catalog/           # Entity definitions
├── config/           # Backstage configurations  
├── docs/             # TechDocs documentation
├── deployment.yaml   # Kubernetes deployment
├── service.yaml      # Kubernetes service
└── README.md         # This file
```

## 🔧 Development

### Prerequisites
- Kubernetes cluster
- PostgreSQL database
- GitHub App configured

### Deployment
```bash
kubectl apply -f .
```

## 📚 Documentation

Complete documentation is available in the `/docs` folder and published via TechDocs.

## 🤝 Contributing

See CONTRIBUTING.md for guidelines.
