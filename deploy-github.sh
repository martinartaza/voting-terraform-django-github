#!/bin/bash

# Script para deployar el proyecto GitHub
echo "🚀 Deployando proyecto desde GitHub..."

# Ir al directorio padre
cd ..

# Copiar cloudbuild.yaml del proyecto GitHub
echo "📝 Copiando cloudbuild.yaml..."
cp voting-terraform-django-github/cloudbuild.yaml .

# Build y deploy
echo "🔨 Build desde GitHub..."
gcloud builds submit --config=cloudbuild.yaml .

# Aplicar Terraform
echo "🚀 Aplicando Terraform..."
terraform taint google_cloud_run_service.django
terraform apply -auto-approve

echo "✅ Deploy completado!"
echo "🌐 El sitio está funcionando en: $(terraform output cloud_run_url)"
echo "🔗 Repo usado: https://github.com/martinartaza/voting-app-django-backoffice" 