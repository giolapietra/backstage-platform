# Developer Guide

## Introduction

This guide helps developers effectively use RDP Backstage for service discovery, documentation, and platform interactions.

## Service Catalog Usage

### Browsing Services

1. **Navigate to Catalog**: Click "Catalog" in the main navigation
2. **Filter by Type**: Use filters to find Components, APIs, Systems, etc.
3. **Search**: Use the search bar to find specific services
4. **View Details**: Click on any service for detailed information

### Understanding Service Information

Each service entry contains:

- **Overview**: Description, ownership, and lifecycle information
- **API**: OpenAPI/Swagger documentation if available
- **Dependencies**: Services this component depends on
- **Dependents**: Services that depend on this component
- **Documentation**: Links to TechDocs and external documentation
- **Source Code**: Links to repositories and code

### Adding Your Service

Create a `catalog-info.yaml` file in your repository root:

```yaml
apiVersion: backstage.io/v1alpha1
kind: Component
metadata:
  name: my-service
  title: My Service
  description: A sample microservice for demonstration
  annotations:
    github.com/project-slug: reevolutiva/my-service
    backstage.io/techdocs-ref: dir:.
spec:
  type: service
  lifecycle: production
  owner: team-backend
  system: my-system
  providesApis:
    - my-api
  consumesApis:
    - user-api
    - payment-api
```

## Software Templates

### Available Templates

RDP provides several templates for rapid development:

#### Microservice Templates
- **Node.js API**: Express-based REST API
- **Python FastAPI**: Modern Python API framework
- **Go Service**: High-performance Go microservice
- **Spring Boot**: Java enterprise application

#### Infrastructure Templates
- **Kubernetes Deployment**: Complete K8s manifests
- **Helm Chart**: Templated Kubernetes applications
- **Terraform Module**: Infrastructure as Code
- **GitHub Actions**: CI/CD workflow templates

### Using Templates

1. **Navigate to Create**: Click "Create" in main navigation
2. **Choose Template**: Select appropriate template
3. **Fill Parameters**: Provide required information
4. **Generate**: Click "Create" to scaffold the project
5. **Clone Repository**: Access your new repository

### Template Parameters

Common parameters include:

- **Name**: Service/component name (kebab-case)
- **Description**: Brief service description
- **Owner**: Team or individual owner
- **Repository**: GitHub repository details
- **System**: Parent system this belongs to

## Documentation Integration

### TechDocs Setup

Add documentation to your service repository:

1. **Create docs folder**: `mkdir docs` in your repo root
2. **Add mkdocs.yml**: Configure MkDocs for your project
3. **Write documentation**: Create markdown files in `docs/`
4. **Update catalog-info.yaml**: Add TechDocs annotation

Example `mkdocs.yml`:

```yaml
site_name: My Service Documentation
repo_url: https://github.com/reevolutiva/my-service

nav:
  - Home: index.md
  - API: api.md
  - Deployment: deployment.md

theme:
  name: material

plugins:
  - techdocs-core
```

### Documentation Best Practices

- **Start with README**: Always have a comprehensive README.md
- **API Documentation**: Include OpenAPI specs for APIs
- **Architecture Diagrams**: Use Mermaid for visual documentation
- **Runbooks**: Document operational procedures
- **Troubleshooting**: Include common issues and solutions

## Development Workflow

### Service Development Lifecycle

1. **Discover**: Use catalog to understand existing services
2. **Plan**: Design your service and its dependencies
3. **Scaffold**: Use software templates to bootstrap
4. **Develop**: Write code following platform standards
5. **Document**: Add comprehensive documentation
6. **Deploy**: Use platform CI/CD pipelines
7. **Monitor**: Use platform observability tools

### API Development

#### API Documentation
- Use OpenAPI 3.0 specification
- Include examples and descriptions
- Document error responses
- Specify authentication requirements

#### API Registration
Add API definition to your `catalog-info.yaml`:

```yaml
apiVersion: backstage.io/v1alpha1
kind: API
metadata:
  name: my-api
  title: My Service API
  description: RESTful API for my service
spec:
  type: openapi
  lifecycle: production
  owner: team-backend
  system: my-system
  definition:
    $text: ./openapi.yaml
```

### Dependency Management

#### Declaring Dependencies
Update your `catalog-info.yaml`:

```yaml
spec:
  consumesApis:
    - user-api
    - payment-api
  dependsOn:
    - resource:postgres-db
    - component:cache-service
```

#### Finding Dependencies
Use the catalog to:
- Browse available APIs
- Check service health and status
- Review API documentation
- Contact service owners

## Integration Patterns

### Common Integration Scenarios

#### Database Access
- Use provided PostgreSQL or MongoDB instances
- Follow connection pooling best practices
- Implement proper error handling and retries

#### Message Queues
- Utilize Redis for caching and pub/sub
- Implement proper message serialization
- Handle dead letter queues

#### External APIs
- Use service mesh for inter-service communication
- Implement circuit breakers and timeouts
- Follow rate limiting guidelines

### Authentication and Authorization

#### Service-to-Service Authentication
- Use Kubernetes service accounts
- Implement JWT tokens for stateless auth
- Follow principle of least privilege

#### User Authentication
- Integrate with platform OAuth providers
- Validate tokens using provided libraries
- Implement proper session management

## Monitoring and Observability

### Metrics Collection

Add Prometheus metrics to your service:

```javascript
const prometheus = require('prom-client');

// Create custom metrics
const httpRequestDuration = new prometheus.Histogram({
  name: 'http_request_duration_seconds',
  help: 'Duration of HTTP requests in seconds',
  labelNames: ['method', 'route', 'status']
});

// Expose metrics endpoint
app.get('/metrics', (req, res) => {
  res.set('Content-Type', prometheus.register.contentType);
  res.end(prometheus.register.metrics());
});
```

### Logging Standards

Use structured logging:

```javascript
const winston = require('winston');

const logger = winston.createLogger({
  level: process.env.LOG_LEVEL || 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.errors({ stack: true }),
    winston.format.json()
  ),
  transports: [
    new winston.transports.Console()
  ]
});

// Log with context
logger.info('Processing request', {
  userId: req.user.id,
  requestId: req.id,
  operation: 'getUserProfile'
});
```

### Health Checks

Implement health check endpoints:

```javascript
app.get('/health', (req, res) => {
  // Check dependencies
  const health = {
    status: 'healthy',
    timestamp: new Date().toISOString(),
    checks: {
      database: await checkDatabase(),
      cache: await checkRedis(),
      external_api: await checkExternalAPI()
    }
  };
  
  res.json(health);
});
```

## Best Practices

### Code Organization
- Follow language-specific conventions
- Use consistent naming patterns
- Implement proper error handling
- Write comprehensive tests

### Security
- Never hardcode secrets
- Use environment variables
- Implement input validation
- Follow OWASP guidelines

### Performance
- Implement caching strategies
- Use connection pooling
- Profile critical paths
- Set appropriate timeouts

### Testing
- Write unit tests for all functions
- Implement integration tests
- Use contract testing for APIs
- Include performance tests

## Getting Help

### Support Resources
- **Platform Team**: platform@reevolutiva.com
- **Developer Chat**: #dev-support
- **Documentation**: This TechDocs site
- **Office Hours**: Tuesdays 2-3 PM

### Common Issues

#### Service Not Appearing in Catalog
1. Check `catalog-info.yaml` syntax
2. Verify repository permissions
3. Check catalog processing logs
4. Ensure proper annotations

#### TechDocs Not Building
1. Verify `mkdocs.yml` configuration
2. Check documentation syntax
3. Review build logs
4. Ensure proper file structure

#### Template Generation Failing
1. Check parameter validation
2. Verify repository permissions
3. Review template logs
4. Contact platform team

Start building amazing services with RDP Backstage! 🚀
