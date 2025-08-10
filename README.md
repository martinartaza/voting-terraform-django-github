# Django Terraform Project - GitHub Integration

Este proyecto despliega una aplicación Django desde un repositorio de GitHub usando Terraform y Google Cloud.


## 🚀 **Cómo usar:**

### **Para deployar cambios:**
```bash
# Desde la raíz del proyecto original
gcloud builds submit --config=cloudbuild.yaml .
terraform taint google_cloud_run_service.django && terraform apply -auto-approve
```


## 📁 **Estructura:**
```
voting-terraform-django-github/
├── main.tf                        # Configuración principal de Terraform
├── variables.tf                   # Definición de variables
├── outputs.tf                     # Salidas del despliegue
├── terraform.tfvars               # Valores de las variables
├── terraform.tfvars.example       # Ejemplo de variables
├── cloudbuild.yaml                # Configuración de Cloud Build
├── deploy-github.sh               # Script de deploy
├── revert-to-original.sh          # Script de reversión
├── readme/                        # Imágenes para la documentación
│   ├── associate_billing_account_1.png
│   ├── associate_billing_account_2.png
│   ├── connect-github.png
│   └── create-trigger.png
└── README.md                      # Este archivo
```

## 🔄 **Flujo de trabajo:**
1. **Desarrollo:** Modificar archivos en `voting-terraform-django-github/`
2. **Testing:** Deploy y probar
3. **Si funciona:** Mover a directorio paralelo
4. **Si falla:** Revertir con comandos del proyecto original

---

## 🚀 Primer Deploy (Sin Configuración Previa)

**¡Importante!** Este proyecto está configurado para funcionar desde el primer deploy sin necesidad de conocer la URL del servicio de antemano.

**Proceso simplificado:**
1. Configurar Google Cloud (facturación, APIs, etc.)
2. Ejecutar `terraform apply -auto-approve`
3. **Obtener la URL** (se genera aunque el servicio no esté funcionando):
   ```bash
   terraform output
   ```
4. **Actualizar la URL en el repositorio `voting-app-django-backoffice/config/settings.py`** (si es diferente a las pre-configuradas)
5. **Rebuild y redeploy:**
   ```bash
   # El build se ejecuta automáticamente al hacer push al repositorio
   # O manualmente:
   gcloud builds submit --config=cloudbuild.yaml .
   terraform taint google_cloud_run_service.django && terraform apply -auto-approve
   ```
6. ¡Listo! El admin de Django ya funciona

---

## 📁 Estructura del Proyecto

```
voting-terraform-django-github/
├── main.tf                 # Configuración principal de Terraform
├── variables.tf            # Definición de variables
├── outputs.tf              # Salidas del despliegue
├── terraform.tfvars        # Valores de las variables
├── terraform.tfvars.example # Ejemplo de variables
├── cloudbuild.yaml         # Configuración de Cloud Build
├── deploy-github.sh        # Script de deploy
├── revert-to-original.sh   # Script de reversión
├── readme/                 # Imágenes para la documentación
│   ├── associate_billing_account_1.png
│   ├── associate_billing_account_2.png
│   ├── connect-github.png
│   └── create-trigger.png
└── README.md               # Este archivo
```

**Nota:** La aplicación Django se encuentra en el repositorio separado `voting-app-django-backoffice` que se clona automáticamente durante el build.
```

---

## 🧱 Requisitos

- Google Cloud SDK (`gcloud`)
- Terraform >= 1.3
- Cuenta de Google Cloud con facturación habilitada

---

## 🚀 Iniciar proyecto en GCP

```bash
gcloud init
gcloud projects create django-project --name="Django Project"
gcloud config set project django-project
```

### ⚠️ Importante: Configurar Cuenta de Facturación

**Después de crear el proyecto, es necesario relacionarlo con una cuenta de facturación. Este paso es inevitable y debe realizarse manualmente desde la consola de Google Cloud.**

1. Ve a la [Consola de Google Cloud](https://console.cloud.google.com/)
2. Selecciona tu proyecto `django-project`
3. Navega a **Facturación** en el menú lateral
4. Haz clic en **Vincular cuenta de facturación**
5. Selecciona una cuenta de facturación existente o crea una nueva

![Asociar cuenta de facturación](readme/associate_billing_account_1.png)
![Asociar cuenta de facturación](readme/associate_billing_account_2.png)

### 🔧 Habilitar APIs de Google Cloud

Una vez configurada la cuenta de facturación, habilita las APIs necesarias:

```bash
gcloud services enable \
  run.googleapis.com \
  artifactregistry.googleapis.com \
  sqladmin.googleapis.com \
  secretmanager.googleapis.com \
  compute.googleapis.com \
  iam.googleapis.com \
  cloudbuild.googleapis.com \
  servicenetworking.googleapis.com
```

### 🔗 Conectar Google Cloud Build con GitHub

**Este paso es necesario una vez por proyecto para permitir que Cloud Build acceda a tu repositorio de GitHub.**

1. Ve a la [Consola de Cloud Build](https://console.cloud.google.com/cloud-build/triggers/connect?project=terraform-django-clean-project)
   - Reemplaza `terraform-django-clean-project` con el ID de tu proyecto
2. Sigue las instrucciones para conectar tu cuenta de GitHub
3. Autoriza el acceso a los repositorios que necesites

![Conectar GitHub con Cloud Build](readme/connect-github.png)

**Nota:** Esta configuración se realiza una sola vez por proyecto y permite que Cloud Build acceda automáticamente a tus repositorios de GitHub para futuros despliegues.

### 🚀 Crear Trigger de Cloud Build

**Después de conectar GitHub, necesitas crear un trigger para automatizar los builds.**

#### Opción 1: Desde la Consola Web (Recomendado)
1. Ve a [Cloud Build Triggers](https://console.cloud.google.com/cloud-build/triggers)
2. Haz clic en **"Crear trigger"**
3. Configura el trigger con:
   - **Nombre**: `terraform-django-clean-project-trigger-push`
   - **Evento**: `Push to a branch`
   - **Repositorio**: Tu repositorio de GitHub
   - **Rama**: `^main$`
   - **Archivo de configuración**: `cloudbuild.yaml`
   - **Service Account**: Selecciona la cuenta de servicio automática (ej: `123456789-compute@developer.gserviceaccount.com`)

![Crear Trigger de Cloud Build](readme/create-trigger.png)


### 🚀 Despliegue Completo

**El despliegue se realiza en dos fases: primero crear todo el entorno, luego activar el build.**

#### Fase 1: Crear Todo el Entorno en la Nube
```bash
terraform init
terraform plan
terraform apply -auto-approve
```

**✅ En esta fase se crea:**
- Base de datos PostgreSQL (Cloud SQL)
- Secretos de Django
- Artifact Registry
- Cloud Run (con imagen temporal)
- Todas las APIs necesarias

#### Fase 2: Activar Build y Actualizar Imagen
1. **Haz un push a tu repositorio** para activar el build automático:
   ```bash
   git add . && git commit -m "Trigger build" && git push
   ```

2. **Espera a que el build termine** (puedes verlo en [Cloud Build](https://console.cloud.google.com/cloud-build/builds))

3. **Actualiza Cloud Run con la imagen real**:
   ```bash
   # Edita main.tf y cambia la imagen temporal por la real:
   # image = "gcr.io/cloud-builders/docker:latest"
   # por:
   # image = "us-central1-docker.pkg.dev/${var.project_id}/django-repo/django:latest"
   
   terraform apply -auto-approve
   ```

4. **Obtén la URL del servicio**:
   ```bash
   terraform output
   ```

**🌐 Tu aplicación Django estará disponible en la URL mostrada**

**Nota:** El primer despliegue usa una imagen temporal. Después del build, se actualiza con la imagen real de Django.

---

## 🗄️ Base de Datos

**El proyecto usa PostgreSQL (Cloud SQL)** para producción. La base de datos se crea automáticamente en Google Cloud SQL.

**Características de la base de datos:**
- ✅ PostgreSQL 14 en Cloud SQL
- ✅ Acceso público habilitado (para compartir con otros servicios)
- ✅ Usuario y contraseña configurados automáticamente
- ✅ Migraciones ejecutadas automáticamente en el deploy

**Información de conexión disponible:**
```bash
# Ver información de conexión
terraform output database_connection_info

# Ver URL completa (sensible)
terraform output database_url
```

**Para desarrollo local:**
- Usa el repositorio `voting-app-django-backoffice` para desarrollo local
- O configura PostgreSQL localmente con las mismas credenciales

**Configuración de dominio personalizado:**
```bash
# Ver información de DNS para Route 53
terraform output dns_configuration

# Cambiar dominio en terraform.tfvars
custom_domain = "tu-dominio.com"
```

---

## ⚙️ Configuraciones Importantes

### CSRF Trusted Origins

**Para el primer deploy:** Las URLs están pre-configuradas en `django-app/config/settings.py` y funcionarán automáticamente.

**Si la URL del servicio cambia después del primer deploy:**

1. **Obtener la nueva URL:**
   ```bash
   terraform output
   ```

2. **Actualizar el repositorio `voting-app-django-backoffice/config/settings.py`:**
   ```python
   CSRF_TRUSTED_ORIGINS = [
       'https://tu-nueva-url.run.app',
       'https://tu-nueva-url-alternativa.run.app',
   ]
   ```

3. **Rebuild y redeploy:**
   ```bash
   # El build se ejecuta automáticamente al hacer push al repositorio
   # O manualmente:
   gcloud builds submit --config=cloudbuild.yaml .
   terraform taint google_cloud_run_service.django && terraform apply -auto-approve
   ```

**Nota:** Para el primer deploy, no necesitas hacer nada. Las URLs están pre-configuradas.

### Credenciales del Superuser

Las credenciales se configuran en `terraform.tfvars`:

```hcl
DJANGO_SUPERUSER_USERNAME = "tu-usuario"
DJANGO_SUPERUSER_EMAIL    = "tu-email@ejemplo.com"
DJANGO_SUPERUSER_PASSWORD = "tu-contraseña"
```

---

## 🔄 Comandos de Rebuild y Deploy

### Rebuild de la imagen Docker

```bash
# El build se ejecuta automáticamente al hacer push al repositorio
# O manualmente:
gcloud builds submit --config=cloudbuild.yaml .
```

### Actualizar Cloud Run con la nueva imagen

```bash
# Opción 1: Forzar recreación del servicio
terraform taint google_cloud_run_service.django
terraform apply -auto-approve

# Opción 2: Solo aplicar cambios (si no hay cambios en Terraform)
terraform apply -auto-approve
```

### Recompilar todo desde cero

```bash
# 1. Rebuild de la imagen (automático al hacer push)
gcloud builds submit --config=cloudbuild.yaml .

# 2. Forzar recreación del servicio
terraform taint google_cloud_run_service.django

# 3. Aplicar cambios
terraform apply -auto-approve
```

### Verificar la base de datos

```bash
# Ver información de conexión
terraform output database_connection_info

# Ver logs de la aplicación
gcloud logging read "resource.type=cloud_run_revision AND resource.labels.service_name=django-service" --limit=10
```

### Verificar el estado

```bash
# Ver la URL del servicio
terraform output

# Ver logs del servicio
gcloud logging read "resource.type=cloud_run_revision AND resource.labels.service_name=django-service" --limit=10
```
