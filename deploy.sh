#!/bin/bash

# --- CONFIGURATION ---
# Run 'gcloud config get-value project' to find your project ID
PROJECT_ID="YOUR_PROJECT_ID"
REGION="us-central1"
SERVICE_NAME="good-habits"

if [ "$PROJECT_ID" = "YOUR_PROJECT_ID" ]; then
    echo "Error: Please edit deploy.sh and set your PROJECT_ID."
    echo "You can find it by running: gcloud config get-value project"
    exit 1
fi

echo "🚀 Starting deployment for project: $PROJECT_ID"

# 1. Enable APIs
echo "Enabling necessary APIs..."
gcloud services enable run.googleapis.com \
                       cloudbuild.googleapis.com \
                       artifactregistry.googleapis.com --project $PROJECT_ID

# 2. Build and Push using Cloud Build
echo "Building and pushing container image..."
gcloud builds submit --tag gcr.io/$PROJECT_ID/$SERVICE_NAME --project $PROJECT_ID

# 3. Deploy to Cloud Run
# Note: We omit APP_URL first to get the URL
echo "Deploying to Cloud Run..."
gcloud run deploy $SERVICE_NAME \
    --image gcr.io/$PROJECT_ID/$SERVICE_NAME \
    --platform managed \
    --region $REGION \
    --allow-unauthenticated \
    --project $PROJECT_ID

# 4. Final step: Get the URL and update environment
URL=$(gcloud run services describe $SERVICE_NAME --platform managed --region $REGION --format 'value(status.url)' --project $PROJECT_ID)

echo "✅ App deployed at: $URL"
echo "🔄 Updating APP_URL in environment variables..."

gcloud run services update $SERVICE_NAME \
    --set-env-vars "APP_URL=$URL,NODE_ENV=production" \
    --platform managed \
    --region $REGION \
    --project $PROJECT_ID

echo "🎉 Deployment complete!"
echo "👉 IMPORTANT: Go to Google Cloud Console and add this to your OAuth Redirect URIs:"
echo "   $URL/auth/google/callback"
