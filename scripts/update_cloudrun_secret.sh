#!/bin/bash
set -e

# Edit nothing here unless you know what you're doing
PROJECT=white-proxy-497610-h6
PROJECT_NUM=742723266434
SERVICE=qlbacpc1
REGION=europe-west1
CONN=white-proxy-497610-h6:us-central1:free-trial-first-project
DB_USER=free-trial-first-project
DB_NAME=meal_db
read -s -p "Enter DB password to store in Secret Manager: " DB_PASS
echo
SECRET_NAME=db-password

echo "Using project: $PROJECT"

# Create or add a version to secret
if ! gcloud secrets describe "$SECRET_NAME" --project="$PROJECT" >/dev/null 2>&1; then
  echo -n "$DB_PASS" | gcloud secrets create "$SECRET_NAME" --data-file=- --project="$PROJECT"
  echo "Secret $SECRET_NAME created."
else
  echo -n "$DB_PASS" | gcloud secrets versions add "$SECRET_NAME" --data-file=- --project="$PROJECT"
  echo "Secret $SECRET_NAME updated."
fi

# Grant Secret Manager access to Cloud Run service account
gcloud secrets add-iam-policy-binding "$SECRET_NAME" \
  --member="serviceAccount:${PROJECT_NUM}-compute@developer.gserviceaccount.com" \
  --role="roles/secretmanager.secretAccessor" \
  --project="$PROJECT"

# Update Cloud Run service: add Cloud SQL instance and inject secret
gcloud run services update "$SERVICE" \
  --region="$REGION" --project="$PROJECT" \
  --add-cloudsql-instances="$CONN" \
  --update-env-vars=DB_HOST=/cloudsql/$CONN,DB_USER=$DB_USER,DB_NAME=$DB_NAME \
  --update-secrets=DB_PASS=projects/$PROJECT_NUM/secrets/$SECRET_NAME:latest \
  --allow-unauthenticated

# Verification hints
echo "\nDone. Verify with:" 
echo "gcloud run services describe $SERVICE --region=$REGION --project=$PROJECT --format='yaml(status)'"
echo "gcloud run services logs read $SERVICE --region=$REGION --project=$PROJECT --limit=50"
echo "curl -I https://$SERVICE-$PROJECT_NUM.$REGION.run.app/api/db_status.php"
