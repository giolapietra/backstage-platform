# RDP Backstage Platform

Welcome to the **Reevolutiva Developer Platform (RDP) Backstage** documentation! 

This comprehensive platform serves as the central hub for developer productivity, service discovery, and platform operations within the Reevolutiva ecosystem.

## 🎯 What is RDP Backstage?

RDP Backstage is a customized implementation of [Spotify's Backstage](https://backstage.io/) platform, specifically tailored for Reevolutiva's cloud-native infrastructure and development workflows. It provides:

- **Service Catalog**: Centralized inventory of all services, APIs, and resources
- **Software Templates**: Scaffolding for rapid service and application development  
- **TechDocs**: Integrated documentation system with this very documentation
- **Platform Engineering**: Tools and workflows for infrastructure management
- **Developer Experience**: Unified interface for all development activities

## 🏗️ Architecture Overview

```mermaid
graph TB
    subgraph "RDP Backstage Platform"
        subgraph "Frontend Layer"
            UI[Backstage UI]
            Catalog[Service Catalog]
            Templates[Software Templates]
            Docs[TechDocs]
        end
        
        subgraph "Backend Layer"
            API[Backstage API]
            Plugins[Plugins System]
            Auth[Authentication]
        end
        
        subgraph "Data Layer"
            PG[(PostgreSQL)]
            Cache[(Redis)]
        end
        
        subgraph "External Integrations"
            GitHub[GitHub]
            K8s[Kubernetes]
            Monitoring[Monitoring Stack]
        end
    end
    
    UI --> API
    Catalog --> API
    Templates --> API
    Docs --> API
    API --> PG
    API --> Cache
    API --> GitHub
    API --> K8s
    API --> Monitoring
```

## 🚀 Quick Start

### Accessing the Platform

- **URL**: [https://backstage.reevolutiva.cl](https://backstage.reevolutiva.cl)
- **Internal URL**: `http://backstage-service.backstage.svc.cluster.local:7000`
- **Health Check**: `/healthcheck`

### First Steps

1. **Explore the Catalog**: Browse available services and components
2. **Review Documentation**: Navigate through TechDocs for detailed guides
3. **Create a Service**: Use software templates to scaffold new services
4. **Join the Team**: Connect with the platform engineering team

## 📚 Documentation Sections

### 🏁 [Getting Started](getting-started/overview.md)
Learn how to install, configure, and begin using RDP Backstage.

### 🏗️ [Architecture](architecture/overview.md) 
Understand the system design, components, and technical decisions.

### 👥 [User Guides](guides/developer.md)
Step-by-step guides for developers and platform engineers.

### ⚙️ [Operations](operations/deployment.md)
Deployment, monitoring, and operational procedures.

### 🔌 [API Reference](api/backend.md)
Technical reference for APIs and plugin development.

### 🤝 [Contributing](contributing/development.md)
Guidelines for contributing to the platform.

## 🎯 Key Features

### Service Catalog
- **Component Discovery**: Automatic discovery of services from Git repositories
- **Ownership Tracking**: Clear ownership and responsibility mapping
- **Dependency Visualization**: Service dependency graphs and relationships
- **API Documentation**: Integrated OpenAPI/Swagger documentation

### Software Templates
- **Microservice Templates**: Rapid scaffolding for new microservices
- **Infrastructure Templates**: Infrastructure-as-Code templates
- **Documentation Templates**: Standard documentation structures
- **Custom Workflows**: Tailored templates for Reevolutiva patterns

### TechDocs Integration
- **Docs-as-Code**: Documentation alongside code in Git repositories
- **Automatic Publishing**: CI/CD integration for documentation updates
- **Search Integration**: Full-text search across all documentation
- **Version Control**: Documentation versioning tied to code releases

### Platform Engineering
- **Infrastructure Visibility**: Kubernetes cluster and resource monitoring
- **Deployment Tracking**: Service deployment status and history
- **Security Scanning**: Integrated security and vulnerability scanning
- **Cost Management**: Resource usage and cost allocation tracking

## 🔧 Platform Status

### Current Version
- **Backstage Core**: `v1.20.x`
- **Image**: `roadiehq/community-backstage-image:latest`
- **Database**: PostgreSQL 13.2
- **Cache**: Redis 7.x
- **Storage**: Longhorn distributed storage

### Health Metrics
- **Uptime**: 99.9%+ target
- **Response Time**: <200ms average
- **Database Performance**: <50ms query average
- **Documentation Coverage**: 85%+ target

## 🛡️ Security & Compliance

- **Authentication**: GitHub OAuth integration
- **Authorization**: Role-based access control (RBAC)
- **Data Protection**: Encrypted at rest and in transit
- **Audit Logging**: Comprehensive audit trail
- **Vulnerability Scanning**: Regular security assessments

## 🤝 Getting Help

### Support Channels
- **Platform Team**: platform@reevolutiva.com
- **Internal Chat**: #platform-support
- **Documentation**: This TechDocs site
- **GitHub Issues**: [rdp-workspace repository](https://github.com/reevolutiva/rdp-workspace)

### Contributing
We welcome contributions! Please see our [Contributing Guidelines](contributing/guidelines.md) for details on:
- Code standards and practices
- Pull request process
- Issue reporting
- Feature requests

---

**Welcome to RDP Backstage - Your Gateway to Platform Excellence!** 🚀
