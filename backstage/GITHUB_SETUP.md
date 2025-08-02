# 🚀 Configuración GitHub para RDP Backstage Platform

## 📋 Resumen

Para resolver todos los problemas de catálogo y habilitar TechDocs completamente, necesitamos configurar GitHub OAuth y Personal Access Token.

## 🎯 Beneficios de Configurar GitHub

✅ **Catálogo funcional**: Sin errores de entidades faltantes  
✅ **TechDocs completo**: Documentación desde repositorio  
✅ **Autenticación OAuth**: Login con GitHub  
✅ **Templates**: Scaffolding de servicios  
✅ **Integración completa**: APIs y workflows  

## 🛠️ Pasos de Configuración

### 1. Crear GitHub OAuth App

1. Ve a GitHub → Settings → Developer settings → OAuth Apps
2. Click "New OAuth App"
3. Completa:
   ```
   Application name: RDP Backstage Platform
   Homepage URL: http://localhost:7007
   Authorization callback URL: http://localhost:7007/api/auth/github/handler/frame
   ```
4. Click "Register application"
5. **Guarda**: Client ID y Client Secret

### 2. Crear Personal Access Token

1. Ve a GitHub → Settings → Developer settings → Personal access tokens
2. Click "Fine-grained tokens" → "Generate new token"
3. Selecciona el repositorio: `reevolutiva/rdp-workspace`
4. Permisos necesarios:
   ```
   Repository permissions:
   ✅ Contents: Read
   ✅ Metadata: Read
   ✅ Pull requests: Read
   ✅ Issues: Read
   
   Account permissions:
   ✅ Email addresses: Read
   ```
5. **Guarda** el token (solo se muestra una vez)

### 3. Ejecutar Configuración Automática

```bash
cd /data/workspace/platforms/rdp/apps/core/backstage/kubernetes/
./setup-github.sh
```

**El script te pedirá:**
1. 🔑 GitHub OAuth Client ID
2. 🔒 GitHub OAuth Client Secret  
3. 🔑 GitHub Personal Access Token

### 4. Verificar Funcionamiento

```bash
# Port-forward
kubectl port-forward svc/backstage 8080:80 -n backstage

# Abrir en navegador
http://localhost:8080
```

**Deberías ver:**
✅ Botón "Sign in with GitHub"  
✅ Catálogo RDP cargado sin errores  
✅ TechDocs funcionando  
✅ Entidades del sistema RDP  

## 🔧 Qué Hace el Script

1. **Crea secrets** en Kubernetes con las credenciales
2. **Aplica configuración** completa con GitHub
3. **Reinicia deployment** para aplicar cambios
4. **Verifica** que todo funcione correctamente

## 📁 Archivos Generados

- `backstage-config-github.yaml`: Configuración completa
- `catalog/catalog-info.yaml`: Entidades RDP
- `catalog/users.yaml`: Usuarios y equipos
- `setup-github.sh`: Script de configuración

## 🎉 Resultado Final

Después de la configuración tendrás:

- 🔐 **Autenticación OAuth** con GitHub
- 📚 **Catálogo completo** con entidades RDP
- 📖 **TechDocs funcional** con documentación del sistema
- 🏗️ **Templates** para crear nuevos servicios
- 🔗 **Integración completa** con el repositorio

---

**¿Tienes las credenciales listas?** → Ejecuta `./setup-github.sh` y en 2 minutos tendrás Backstage completamente funcional 🚀
