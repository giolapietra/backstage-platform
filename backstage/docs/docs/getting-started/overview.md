# Getting Started with RDP Backstage

## Overview

RDP Backstage is your central developer platform, providing service discovery, documentation, and development tools in one unified interface.

## Prerequisites

Before you begin, ensure you have:

- Access to the RDP Kubernetes cluster
- GitHub account with appropriate organization permissions
- Basic familiarity with Kubernetes and cloud-native concepts

## Accessing the Platform

### Web Interface

Navigate to: **https://backstage.rdp.local**

Default authentication:
- **Guest Access**: Available for read-only operations
- **GitHub OAuth**: For full platform access

### Health Check

Verify platform status:
```bash
curl -I https://backstage.rdp.local/healthcheck
# Expected: HTTP/1.1 200 OK
```

## First Login

1. **Visit the Platform**: Open https://backstage.rdp.local
2. **Choose Authentication**: Select "GitHub" for full access or "Guest" for exploration
3. **Complete OAuth**: Follow GitHub authentication flow
4. **Explore Dashboard**: Navigate the main interface

## Navigation Overview

### Main Sections

- **Home**: Dashboard with recent activity and notifications
- **Catalog**: Browse services, components, and APIs
- **Create**: Access software templates and scaffolding tools
- **API Docs**: Explore API documentation and specifications
- **TechDocs**: Access integrated documentation (this site!)

### Quick Actions

- **Search**: Use global search (Ctrl+K) to find services and docs
- **Favorites**: Star frequently used components
- **Profile**: Access user settings and preferences

## Next Steps

1. **[Explore the Catalog](../guides/catalog.md)**: Discover available services
2. **[Read Architecture Guide](../architecture/overview.md)**: Understand system design
3. **[Try Software Templates](../guides/templates.md)**: Create your first service
4. **[Join the Community](../contributing/guidelines.md)**: Connect with the team

## Getting Help

- **Platform Team**: platform@reevolutiva.com
- **Internal Chat**: #platform-support
- **Documentation**: Browse TechDocs sections
- **Support Issues**: Create GitHub issues for bug reports
