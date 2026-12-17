#!/usr/bin/env bash
# Phase 2 - Script-1 : stocker les identifiants RDS dans AWS Secrets Manager
# A lancer dans AWS CloudShell (us-east-1) ou Git Bash avec AWS CLI configurée (creds Learner Lab).
# Remplacer les 3 valeurs ci-dessous par celles données par Ayoub. NE PAS COMMIT avec le vrai mot de passe.
set -euo pipefail
RDS_ENDPOINT="<ENDPOINT_RDS>"     # ex: xxx.abcdefg.us-east-1.rds.amazonaws.com
DB_USER="nodeapp"
DB_PASSWORD="<MOT_DE_PASSE_RDS>"
DB_NAME="STUDENTS"

aws secretsmanager create-secret \
  --region us-east-1 \
  --name Mydbsecret \
  --description "Identifiants RDS pour l'app dossiers etudiants" \
  --secret-string "{\"user\":\"$DB_USER\",\"password\":\"$DB_PASSWORD\",\"host\":\"$RDS_ENDPOINT\",\"db\":\"$DB_NAME\"}"

# Verification (capture d'ecran Phase 2) :
aws secretsmanager describe-secret --region us-east-1 --secret-id Mydbsecret \
  --query '{Nom:Name,ARN:ARN,Cree:CreatedDate}' --output table
# Si le secret existe deja et qu'il faut le corriger :
#   aws secretsmanager put-secret-value --secret-id Mydbsecret --secret-string '{...}'
