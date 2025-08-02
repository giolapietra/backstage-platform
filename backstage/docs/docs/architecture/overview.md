# RDP Backstage Architecture

## System Overview

RDP Backstage follows a microservices architecture with clear separation of concerns across frontend, backend, and data layers.

## High-Level Architecture

```mermaid
graph TB
    subgraph "External Users"
        Dev[Developers]
        PE[Platform Engineers]
        Guest[Guest Users]
    end
    
    subgraph "Load Balancer & Ingress"
        Traefik[Traefik Ingress]
        TLS[TLS Termination]
    end
    
    subgraph "Backstage Application"
        subgraph "Frontend (React)"
            UI[Backstage UI]
            Catalog[Service Catalog]
            Templates[Software Templates]
            Docs[TechDocs Viewer]
        end
        
        subgraph "Backend (Node.js)"
            API[Core API]
            Auth[Authentication Service]
            Catalog_BE[Catalog Backend]
            Scaffolder[Scaffolder Backend]
            TechDocs_BE[TechDocs Backend]
            Search[Search Service]
        end
    end
    
    subgraph "Data Layer"
        PG[(PostgreSQL)]
        Redis[(Redis Cache)]
    end
    
    subgraph "External Integrations"
        GitHub[GitHub API]
        K8s[Kubernetes API]
        Prometheus[Prometheus]
        Grafana[Grafana]
    end
    
    subgraph "Storage"
        Longhorn[Longhorn Storage]
        DocStorage[Documentation Storage]
    end
    
    Dev --> Traefik
    PE --> Traefik
    Guest --> Traefik
    
    Traefik --> TLS
    TLS --> UI
    
    UI --> API
    Catalog --> Catalog_BE
    Templates --> Scaffolder
    Docs --> TechDocs_BE
    
    API --> Auth
    API --> PG
    API --> Redis
    
    Catalog_BE --> GitHub
    Scaffolder --> GitHub
    TechDocs_BE --> DocStorage
    Search --> PG
    
    API --> K8s
    API --> Prometheus
    API --> Grafana
    
    PG --> Longhorn
    Redis --> Longhorn
    DocStorage --> Longhorn
```

## Component Architecture

### Frontend Layer

#### Backstage UI Framework
- **Technology**: React 18+ with TypeScript
- **Routing**: React Router for SPA navigation
- **State Management**: Context API and hooks
- **Styling**: Material-UI components with custom theming

#### Key Frontend Components
- **App Layout**: Navigation, header, sidebar structure
- **Service Catalog**: Component browser and details views
- **Software Templates**: Interactive scaffolding wizard
- **TechDocs Reader**: Markdown documentation renderer
- **Search Interface**: Global search with faceted filtering

### Backend Layer

#### Core API Server
- **Technology**: Node.js with Express framework
- **Architecture**: Plugin-based modular system
- **Authentication**: Passport.js with OAuth providers
- **Authorization**: Role-based access control (RBAC)

#### Backend Services

##### Catalog Service
- **Purpose**: Service and component metadata management
- **Features**: 
  - Entity ingestion from Git repositories
  - Relationship mapping and dependency tracking
  - Ownership and lifecycle management
  - API registration and documentation

##### Scaffolder Service
- **Purpose**: Code and infrastructure generation
- **Features**:
  - Template-based project scaffolding
  - Git repository creation and initialization
  - CI/CD pipeline setup
  - Custom action execution

##### TechDocs Service
- **Purpose**: Documentation generation and serving
- **Features**:
  - MkDocs integration for static site generation
  - Documentation discovery and indexing
  - Version management and publishing
  - Search indexing integration

##### Search Service
- **Purpose**: Full-text search across platform entities
- **Features**:
  - PostgreSQL full-text search
  - Entity indexing and ranking
  - Faceted search filters
  - Search analytics

### Data Layer

#### PostgreSQL Database
- **Version**: 13.2 with optimal configuration
- **Purpose**: Primary data store for all Backstage entities
- **Schema**:
  - Entity metadata and relationships
  - User profiles and authentication
  - Template definitions and executions
  - Search indexes and analytics

```mermaid
erDiagram
    ENTITIES ||--o{ ENTITY_RELATIONS : has
    ENTITIES ||--o{ ENTITY_SEARCH : indexed_in
    USERS ||--o{ USER_ENTITIES : owns
    TEMPLATES ||--o{ TEMPLATE_EXECUTIONS : executed_by
    
    ENTITIES {
        string entity_id PK
        string kind
        string namespace
        string name
        jsonb spec
        jsonb metadata
        timestamp created_at
        timestamp updated_at
    }
    
    ENTITY_RELATIONS {
        string source_entity_id FK
        string target_entity_id FK
        string relation_type
    }
    
    USERS {
        string user_id PK
        string provider
        string provider_id
        jsonb profile
        timestamp last_login
    }
    
    TEMPLATES {
        string template_id PK
        string name
        jsonb spec
        string repository_url
        string path
    }
```

#### Redis Cache
- **Version**: 7.x with persistence enabled
- **Purpose**: Performance optimization and session storage
- **Use Cases**:
  - API response caching
  - Session data storage
  - Rate limiting counters
  - Background job queues

### Integration Layer

#### GitHub Integration
- **Authentication**: OAuth App with organization access
- **Catalog Discovery**: Automatic repository scanning for `catalog-info.yaml`
- **Template Actions**: Repository creation and code push
- **Webhook Support**: Real-time catalog updates

#### Kubernetes Integration
- **Service Account**: Cluster-wide read access for resource discovery
- **Resource Monitoring**: Pod, Service, Deployment status tracking
- **Namespace Management**: Multi-tenant resource organization
- **Custom Resources**: Support for CRDs and operators

## Security Architecture

### Authentication Flow

```mermaid
sequenceDiagram
    participant User
    participant Frontend
    participant Backend
    participant GitHub
    participant Database
    
    User->>Frontend: Access platform
    Frontend->>Backend: Check authentication
    Backend->>Frontend: Redirect to OAuth
    Frontend->>GitHub: OAuth authorization
    GitHub->>Frontend: Authorization code
    Frontend->>Backend: Exchange code for token
    Backend->>GitHub: Validate token
    GitHub->>Backend: User profile
    Backend->>Database: Store/update user
    Backend->>Frontend: Session cookie
    Frontend->>User: Authenticated access
```

### Authorization Model

#### Role-Based Access Control (RBAC)
- **Roles**: Admin, Developer, Viewer, Guest
- **Permissions**: Create, Read, Update, Delete, Execute
- **Scope**: Global, Namespace, Entity-level

#### Security Policies
- **Network**: Ingress controls and internal service mesh
- **Data**: Encryption at rest and in transit
- **Secrets**: Kubernetes secrets with automatic rotation
- **Audit**: Comprehensive logging and monitoring

## Deployment Architecture

### Kubernetes Deployment

```mermaid
graph TB
    subgraph "Kubernetes Cluster"
        subgraph "backstage Namespace"
            subgraph "Application Pods"
                BS_Pod[backstage-app]
            end
            
            subgraph "Database Pods"
                PG_Pod[postgresql]
                Redis_Pod[redis]
            end
            
            subgraph "Services"
                BS_Svc[backstage-service]
                PG_Svc[postgres-service]
                Redis_Svc[redis-service]
            end
            
            subgraph "Storage"
                PG_PVC[postgres-data]
                Redis_PVC[redis-data]
                Docs_PVC[techdocs-data]
            end
            
            subgraph "Configuration"
                Config[backstage-config]
                Secrets[auth-secrets]
                Catalog[rdp-catalog]
            end
        end
        
        subgraph "Ingress"
            Ingress[backstage-ingress]
        end
    end
    
    BS_Pod --> Config
    BS_Pod --> Secrets
    BS_Pod --> Catalog
    BS_Pod --> PG_PVC
    BS_Pod --> Docs_PVC
    
    PG_Pod --> PG_PVC
    Redis_Pod --> Redis_PVC
    
    BS_Svc --> BS_Pod
    PG_Svc --> PG_Pod
    Redis_Svc --> Redis_Pod
    
    Ingress --> BS_Svc
```

### Resource Requirements

#### Production Specifications
- **Backstage App**:
  - CPU: 500m request, 2 cores limit
  - Memory: 1Gi request, 4Gi limit
  - Replicas: 2 (HA configuration)

- **PostgreSQL**:
  - CPU: 250m request, 1 core limit
  - Memory: 512Mi request, 2Gi limit
  - Storage: 10Gi persistent volume

- **Redis**:
  - CPU: 100m request, 500m limit
  - Memory: 256Mi request, 1Gi limit
  - Storage: 1Gi persistent volume

## Performance Characteristics

### Scalability Metrics
- **Concurrent Users**: 100+ supported
- **Entity Count**: 10,000+ components tracked
- **API Throughput**: 1000+ requests/minute
- **Documentation Pages**: 5,000+ technical documents

### Optimization Features
- **CDN Integration**: Static asset caching
- **Database Indexing**: Optimized queries for large catalogs
- **Background Processing**: Async entity ingestion
- **Connection Pooling**: Efficient database connections

## Monitoring and Observability

### Health Monitoring
- **Application Health**: `/healthcheck` endpoint
- **Database Health**: Connection and query monitoring
- **Cache Health**: Redis connection and memory usage
- **External Services**: GitHub API rate limiting

### Metrics Collection
- **Prometheus Integration**: Custom metrics exposition
- **Grafana Dashboards**: Visual performance monitoring
- **Log Aggregation**: Centralized logging with structured format
- **Distributed Tracing**: Request flow across services

This architecture provides a robust, scalable foundation for the RDP platform while maintaining security, performance, and operational excellence.
